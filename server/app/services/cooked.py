from datetime import UTC, datetime
from decimal import Decimal
from uuid import UUID

from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import ConflictError, InsufficientStockError, NotFoundError
from app.models.ingredient import Ingredient
from app.models.pantry import PantryItem
from app.models.planner import CookedLog, CookedLogItem
from app.models.user import User
from app.repositories import pantry as pantry_repository
from app.repositories import planner as planner_repository
from app.repositories import recipes as recipe_repository
from app.schemas.domain import CookedLogItemOut, CookedLogOut, CookedLogCreate
from app.services.domain_units import base_to_unit_factor, to_base_quantity
from app.services.idempotency import run_once


async def _log_out(session: AsyncSession, log: CookedLog) -> CookedLogOut:
    items = await planner_repository.items_for_log(session, log.id)
    return CookedLogOut(
        id=log.id,
        recipe_id=log.recipe_id,
        meal_plan_entry_id=log.meal_plan_entry_id,
        servings=log.servings,
        cooked_at=log.cooked_at,
        undone_at=log.undone_at,
        items=[
            CookedLogItemOut(
                ingredient_id=item.ingredient_id,
                name=item.ingredient_name,
                amount=item.quantity_original,
                unit=item.unit_original,
                amount_base=item.quantity_base,
                base_unit=item.base_unit,
            )
            for item in items
        ],
    )


async def list_logs(session: AsyncSession, user: User) -> list[CookedLogOut]:
    logs = await planner_repository.logs_for_user(session, user.id)
    return [await _log_out(session, log) for log in logs]


async def _validated_entry(
    session: AsyncSession, user: User, data: CookedLogCreate
) -> None:
    if data.meal_plan_entry_id is None:
        return
    entry = await planner_repository.lock_entry(session, data.meal_plan_entry_id)
    if entry is None:
        raise NotFoundError("Menu rencana tidak ditemukan")
    plan = await planner_repository.get_plan_for_user(
        session, user.id, entry.meal_plan_id
    )
    if plan is None or entry.recipe_id != data.recipe_id:
        raise NotFoundError("Menu rencana tidak ditemukan")
    existing = await planner_repository.get_log_for_entry(
        session, user.id, entry.id
    )
    if existing is not None:
        raise ConflictError("Menu ini sudah pernah dicatat sebagai selesai")


async def _apply_create_log(
    session: AsyncSession,
    user: User,
    data: CookedLogCreate,
    client_request_id: str | None,
) -> CookedLog:
    await _validated_entry(session, user, data)
    recipe = await recipe_repository.get_recipe(session, data.recipe_id)
    if recipe is None:
        raise NotFoundError("Resep tidak ditemukan")
    if recipe.servings <= 0:
        raise ConflictError("Porsi resep tidak valid")
    recipe_rows = await recipe_repository.recipe_ingredients(session, recipe.id)
    if not recipe_rows:
        raise ConflictError("Resep belum memiliki daftar bahan")
    ingredient_ids = [ingredient.id for _, ingredient in recipe_rows]
    pantry_rows = await pantry_repository.lock_for_ingredients(
        session, user.id, ingredient_ids
    )
    pantry_by_ingredient = {item.ingredient_id: item for item in pantry_rows}
    scale = Decimal(data.servings) / Decimal(recipe.servings)
    deductions: list[tuple[PantryItem, Ingredient, Decimal, Decimal]] = []
    shortages = []
    for recipe_ingredient, ingredient in recipe_rows:
        pantry_item = pantry_by_ingredient.get(ingredient.id)
        needed_base, _ = await to_base_quantity(
            session,
            ingredient,
            recipe_ingredient.quantity * scale,
            recipe_ingredient.unit,
        )
        available = pantry_item.quantity_base if pantry_item is not None else Decimal(0)
        if pantry_item is None or available < needed_base:
            shortages.append(
                {
                    "ingredient_id": str(ingredient.id),
                    "name": ingredient.name,
                    "needed": str(needed_base),
                    "available": str(available),
                    "unit": ingredient.base_unit,
                }
            )
        else:
            factor = await base_to_unit_factor(
                session,
                ingredient.id,
                ingredient.base_unit,
                pantry_item.unit_original,
            )
            if factor is None:
                pantry_item.quantity_original = pantry_item.quantity_base
                pantry_item.unit_original = ingredient.base_unit
                factor = Decimal(1)
            deductions.append(
                (pantry_item, ingredient, needed_base, needed_base / factor)
            )
    if shortages:
        raise InsufficientStockError(details={"shortages": shortages})

    now = datetime.now(UTC)
    log = CookedLog(
        user_id=user.id,
        meal_plan_entry_id=data.meal_plan_entry_id,
        recipe_id=recipe.id,
        servings=data.servings,
        cooked_at=now,
        client_request_id=client_request_id,
    )
    session.add(log)
    await session.flush()
    for pantry_item, ingredient, needed_base, needed_original in deductions:
        pantry_item.quantity_base -= needed_base
        pantry_item.quantity_original -= needed_original
        session.add(
            CookedLogItem(
                cooked_log_id=log.id,
                pantry_item_id=pantry_item.id,
                ingredient_id=ingredient.id,
                ingredient_name=ingredient.name,
                base_unit=ingredient.base_unit,
                quantity_original=needed_original,
                unit_original=pantry_item.unit_original,
                quantity_base=needed_base,
            )
        )
    await session.flush()
    return log


async def create_log(
    session: AsyncSession,
    user: User,
    data: CookedLogCreate,
    client_request_id: str | None = None,
) -> CookedLogOut:
    log = await run_once(
        session,
        client_request_id,
        (
            (lambda: planner_repository.get_log_by_client_request(
                session, user.id, client_request_id
            ))
            if client_request_id is not None
            else None
        ),
        lambda: _apply_create_log(session, user, data, client_request_id),
    )
    await session.commit()
    await session.refresh(log)
    return await _log_out(session, log)


async def _restore_item(
    session: AsyncSession, user: User, item: CookedLogItem
) -> None:
    pantry_item = None
    if item.pantry_item_id is not None:
        pantry_item = await pantry_repository.get_for_user(
            session, user.id, item.pantry_item_id
        )
    ingredient = (
        await session.get(Ingredient, item.ingredient_id)
        if item.ingredient_id is not None
        else None
    )
    if ingredient is None:
        from app.repositories import ingredients as ingredient_repository

        ingredient = await ingredient_repository.find_visible_by_name(
            session, user.id, item.ingredient_name
        )
    if ingredient is None:
        ingredient = Ingredient(
            owner_id=user.id,
            name=item.ingredient_name,
            base_unit=item.base_unit,
        )
        session.add(ingredient)
        await session.flush()
    if pantry_item is None:
        pantry_item = await pantry_repository.get_for_ingredient(
            session, user.id, ingredient.id
        )
    if pantry_item is None:
        factor = await base_to_unit_factor(
            session, ingredient.id, ingredient.base_unit, item.unit_original
        )
        unit = item.unit_original if factor is not None else ingredient.base_unit
        quantity = item.quantity_original if factor is not None else item.quantity_base
        session.add(
            PantryItem(
                user_id=user.id,
                ingredient_id=ingredient.id,
                ingredient_owner_id=ingredient.owner_id,
                quantity_original=quantity,
                unit_original=unit,
                quantity_base=item.quantity_base,
            )
        )
        return
    factor = await base_to_unit_factor(
        session, ingredient.id, ingredient.base_unit, pantry_item.unit_original
    )
    if factor is None:
        pantry_item.unit_original = ingredient.base_unit
        pantry_item.quantity_original = pantry_item.quantity_base + item.quantity_base
    else:
        pantry_item.quantity_original += item.quantity_base / factor
    pantry_item.quantity_base += item.quantity_base


async def _apply_undo_log(
    session: AsyncSession,
    user: User,
    log_id: UUID,
    client_request_id: str | None,
) -> CookedLog:
    log = await planner_repository.lock_log_for_user(session, user.id, log_id)
    if log is None or log.reversal_of_id is not None:
        raise NotFoundError("Catatan masak tidak ditemukan")
    if log.undone_at is not None or await planner_repository.get_reversal(session, log.id):
        raise ConflictError("Catatan masak sudah dibatalkan")
    items = await planner_repository.items_for_log(session, log.id)
    for item in items:
        await _restore_item(session, user, item)
    log.undone_at = datetime.now(UTC)
    reversal = CookedLog(
        user_id=user.id,
        recipe_id=log.recipe_id,
        servings=log.servings,
        cooked_at=datetime.now(UTC),
        reversal_of_id=log.id,
        client_request_id=client_request_id,
    )
    session.add(reversal)
    await session.flush()
    return reversal


async def undo_log(
    session: AsyncSession,
    user: User,
    log_id: UUID,
    client_request_id: str | None = None,
) -> CookedLogOut:
    reversal = await run_once(
        session,
        client_request_id,
        (
            (lambda: planner_repository.get_log_by_client_request(
                session, user.id, client_request_id
            ))
            if client_request_id is not None
            else None
        ),
        lambda: _apply_undo_log(session, user, log_id, client_request_id),
    )
    await session.commit()
    original = (
        await session.get(CookedLog, reversal.reversal_of_id)
        if reversal.reversal_of_id is not None
        else reversal
    )
    await session.refresh(original)
    return await _log_out(session, original)
