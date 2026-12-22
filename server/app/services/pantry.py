from datetime import UTC, date, datetime, time, timedelta
from decimal import Decimal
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
from app.services.domain_units import to_base_quantity


def _as_datetime(value: date | None) -> datetime | None:
    if value is None:
        return None
    return datetime.combine(value, time.min, tzinfo=UTC)


def _expiry(item: PantryItem, ingredient: Ingredient) -> datetime | None:
    if item.exact_expiry is not None:
        return item.exact_expiry
    if ingredient.shelf_life_days is None:
        return None
    start = item.purchased_at or item.created_at
    return start + timedelta(days=ingredient.shelf_life_days)


def _status(item: PantryItem, ingredient: Ingredient, now: datetime) -> str:
    if item.quantity_base <= 0:
        return "Habis"
    expiry = _expiry(item, ingredient)
    if expiry is not None and expiry <= now + timedelta(days=3):
        return "Segera"
    return "Aman"


def _pantry_out(
    item: PantryItem, ingredient: Ingredient, now: datetime
) -> PantryOut:
    return PantryOut(
        id=item.id,
        ingredient_id=ingredient.id,
        name=ingredient.name,
        quantity=item.quantity_original,
        unit=item.unit_original,
        quantity_base=item.quantity_base,
        base_unit=ingredient.base_unit,
        purchased_at=item.purchased_at,
        exact_expiry=item.exact_expiry,
        estimated_expiry=_expiry(item, ingredient),
        expiry_is_estimate=item.exact_expiry is None,
        shelf_life_days=ingredient.shelf_life_days,
        personal=ingredient.owner_id is not None,
        status=_status(item, ingredient, now),
    )


async def list_ingredients(
    session: AsyncSession, user: User, query: str | None
) -> list[IngredientOut]:
    rows = await ingredient_repository.list_visible(session, user.id, query, 100)
    return [
        IngredientOut(
            id=row.id,
            name=row.name,
            base_unit=row.base_unit,
            shelf_life_days=row.shelf_life_days,
            personal=row.owner_id is not None,
        )
        for row in rows
    ]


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
    now = datetime.now(UTC)
    return [_pantry_out(row, ingredients[row.ingredient_id], now) for row in rows]


async def add_pantry_item(
    session: AsyncSession, user: User, data: PantryCreate
) -> PantryOut:
    normalized_name = " ".join(data.name.strip().split())
    if data.personal:
        ingredient = await ingredient_repository.find_personal_by_name(
            session, user.id, normalized_name
        )
        if ingredient is None:
            ingredient = Ingredient(
                owner_id=user.id,
                name=normalized_name,
                base_unit=data.unit.strip(),
                shelf_life_days=None,
            )
            session.add(ingredient)
            await session.flush()
    else:
        ingredient = await ingredient_repository.find_visible_by_name(
            session, user.id, normalized_name
        )
        if ingredient is None or ingredient.owner_id is not None:
            raise NotFoundError("Bahan tidak ada di katalog; tandai sebagai bahan pribadi")

    base_quantity, _ = await to_base_quantity(
        session, ingredient, data.quantity, data.unit
    )
    existing = await pantry_repository.get_for_ingredient(
        session, user.id, ingredient.id
    )
    purchased_at = _as_datetime(data.purchased_at) or datetime.now(UTC)
    exact_expiry = _as_datetime(data.exact_expiry)
    if existing is None:
        item = PantryItem(
            user_id=user.id,
            ingredient_id=ingredient.id,
            ingredient_owner_id=ingredient.owner_id,
            quantity_original=data.quantity,
            unit_original=data.unit.strip(),
            quantity_base=base_quantity,
            purchased_at=purchased_at,
            exact_expiry=exact_expiry,
        )
        session.add(item)
    else:
        if existing.unit_original.strip().lower() == data.unit.strip().lower():
            existing.quantity_original += data.quantity
        else:
            existing.quantity_original = existing.quantity_base + base_quantity
            existing.unit_original = ingredient.base_unit
        existing.quantity_base += base_quantity
        existing.purchased_at = purchased_at
        if exact_expiry is not None:
            existing.exact_expiry = exact_expiry
        item = existing
    await session.commit()
    await session.refresh(item)
    return _pantry_out(item, ingredient, datetime.now(UTC))


async def update_pantry_item(
    session: AsyncSession, user: User, item_id: UUID, data: PantryUpdate
) -> PantryOut:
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
    if "purchased_at" in data.model_fields_set:
        item.purchased_at = _as_datetime(data.purchased_at)
    if "exact_expiry" in data.model_fields_set:
        item.exact_expiry = _as_datetime(data.exact_expiry)
    await session.commit()
    await session.refresh(item)
    return _pantry_out(item, ingredient, datetime.now(UTC))


async def delete_pantry_item(
    session: AsyncSession, user: User, item_id: UUID
) -> None:
    item = await pantry_repository.get_for_user(session, user.id, item_id)
    if item is None:
        raise NotFoundError("Bahan stok tidak ditemukan")
    await session.delete(item)
    await session.commit()
