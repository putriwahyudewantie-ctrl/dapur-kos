from uuid import UUID

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import AppError, NotFoundError
from app.models.ingredient import Ingredient
from app.models.pantry import PantryItem
from app.models.user import User
from app.repositories import ingredients as ingredient_repository
from app.repositories import pantry as pantry_repository
from app.schemas.domain import IngredientOut, PantryCreate, PantryOut, PantryUpdate
from app.services.domain_units import normalize_unit, to_base_quantity
from app.services.idempotency import run_once


def _status(item: PantryItem) -> str:
    return "Habis" if item.quantity_base <= 0 else "Aman"


def _pantry_out(item: PantryItem, ingredient: Ingredient) -> PantryOut:
    return PantryOut(
        id=item.id,
        ingredient_id=ingredient.id,
        name=ingredient.name,
        quantity=item.quantity_original,
        unit=item.unit_original,
        quantity_base=item.quantity_base,
        base_unit=ingredient.base_unit,
        personal=ingredient.owner_id is not None,
        status=_status(item),
    )


async def list_ingredients(
    session: AsyncSession, user: User | None, query: str | None
) -> list[IngredientOut]:
    user_id = user.id if user is not None else None
    rows = await ingredient_repository.list_visible(session, user_id, query, 100)
    conversions = await ingredient_repository.list_conversions_for_ingredients(
        session, [row.id for row in rows]
    )
    result: list[IngredientOut] = []
    for row in rows:
        base = normalize_unit(row.base_unit)
        units: list[str] = [row.base_unit]
        seen = {base}
        for conv in conversions:
            if conv.ingredient_id not in (None, row.id):
                continue
            if normalize_unit(conv.to_unit) != base:
                continue
            unit_key = normalize_unit(conv.from_unit)
            if unit_key not in seen:
                units.append(conv.from_unit)
                seen.add(unit_key)
        result.append(
            IngredientOut(
                id=row.id,
                name=row.name,
                base_unit=row.base_unit,
                personal=row.owner_id is not None,
                available_units=units,
            )
        )
    return result


async def list_pantry(
    session: AsyncSession,
    user: User,
    status: str | None = None,
    offset: int = 0,
    limit: int = 100,
) -> list[PantryOut]:
    out_of_stock = None
    if status == "habis":
        out_of_stock = True
    elif status == "tersedia":
        out_of_stock = False
    elif status is not None:
        raise AppError("Filter status harus habis atau tersedia")
    rows = await pantry_repository.list_for_user(
        session, user.id, out_of_stock, offset, limit
    )
    ingredients = {
        row.id: row
        for row in (
            await session.scalars(
                select(Ingredient).where(
                    Ingredient.id.in_([item.ingredient_id for item in rows])
                )
            )
        ).all()
    }
    return [_pantry_out(row, ingredients[row.ingredient_id]) for row in rows]


async def _apply_add_pantry(
    session: AsyncSession,
    user: User,
    data: PantryCreate,
    client_request_id: str | None,
) -> PantryItem:
    normalized_name = " ".join(data.name.strip().split())
    visible = await ingredient_repository.find_visible_by_name(
        session, user.id, normalized_name
    )
    use_catalog = not data.personal
    if data.personal and visible is not None and visible.owner_id is None:
        try:
            await to_base_quantity(session, visible, data.quantity, data.unit)
        except AppError:
            use_catalog = False
        else:
            use_catalog = True
    if use_catalog:
        ingredient = visible
        if ingredient is None or ingredient.owner_id is not None:
            raise NotFoundError("Bahan tidak ada di katalog; tandai sebagai bahan pribadi")
    else:
        ingredient = await ingredient_repository.find_personal_by_name(
            session, user.id, normalized_name
        )
        if ingredient is None:
            ingredient = Ingredient(
                owner_id=user.id,
                name=normalized_name,
                base_unit=normalize_unit(data.unit),
            )
            session.add(ingredient)
            await session.flush()

    base_quantity, _ = await to_base_quantity(
        session, ingredient, data.quantity, data.unit
    )
    existing = await pantry_repository.get_for_ingredient(
        session, user.id, ingredient.id
    )
    if existing is None:
        item = PantryItem(
            user_id=user.id,
            ingredient_id=ingredient.id,
            ingredient_owner_id=ingredient.owner_id,
            quantity_original=data.quantity,
            unit_original=data.unit.strip(),
            quantity_base=base_quantity,
            client_request_id=client_request_id,
        )
        session.add(item)
    else:
        if normalize_unit(existing.unit_original) == normalize_unit(data.unit):
            existing.quantity_original += data.quantity
        else:
            existing.quantity_original = existing.quantity_base + base_quantity
            existing.unit_original = ingredient.base_unit
        existing.quantity_base += base_quantity
        existing.client_request_id = client_request_id
        item = existing
    await session.flush()
    return item


async def add_pantry_item(
    session: AsyncSession,
    user: User,
    data: PantryCreate,
    client_request_id: str | None = None,
) -> PantryOut:
    item = await run_once(
        session,
        client_request_id,
        (
            (lambda: pantry_repository.get_by_client_request(
                session, user.id, client_request_id
            ))
            if client_request_id is not None
            else None
        ),
        lambda: _apply_add_pantry(session, user, data, client_request_id),
    )
    await session.commit()
    ingredient = await session.get(Ingredient, item.ingredient_id)
    await session.refresh(item)
    return _pantry_out(item, ingredient)


async def _apply_update_pantry(
    session: AsyncSession,
    user: User,
    item_id: UUID,
    data: PantryUpdate,
    client_request_id: str | None,
) -> PantryItem:
    item = await pantry_repository.get_for_user(session, user.id, item_id)
    if item is None:
        raise NotFoundError("Bahan stok tidak ditemukan")
    ingredient = await session.get(Ingredient, item.ingredient_id)
    if ingredient is None:
        raise NotFoundError("Bahan tidak ditemukan")
    unit = data.unit or item.unit_original
    quantity = data.quantity if data.quantity is not None else item.quantity_original
    base_quantity, _ = await to_base_quantity(session, ingredient, quantity, unit)
    item.quantity_original = quantity
    item.unit_original = unit.strip()
    item.quantity_base = base_quantity
    item.client_request_id = client_request_id
    await session.flush()
    return item


async def update_pantry_item(
    session: AsyncSession,
    user: User,
    item_id: UUID,
    data: PantryUpdate,
    client_request_id: str | None = None,
) -> PantryOut:
    item = await run_once(
        session,
        client_request_id,
        (
            (lambda: pantry_repository.get_by_client_request(
                session, user.id, client_request_id
            ))
            if client_request_id is not None
            else None
        ),
        lambda: _apply_update_pantry(
            session, user, item_id, data, client_request_id
        ),
    )
    await session.commit()
    ingredient = await session.get(Ingredient, item.ingredient_id)
    await session.refresh(item)
    return _pantry_out(item, ingredient)


async def delete_pantry_item(
    session: AsyncSession,
    user: User,
    item_id: UUID,
    client_request_id: str | None = None,
) -> None:
    item = await pantry_repository.get_for_user(session, user.id, item_id)
    if item is None:
        if client_request_id is not None:
            return
        raise NotFoundError("Bahan stok tidak ditemukan")
    await session.delete(item)
    await session.commit()
