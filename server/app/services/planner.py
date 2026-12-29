from collections import defaultdict
from datetime import date, timedelta
from decimal import Decimal
from uuid import UUID

from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import AppError, NotFoundError
from app.models.planner import MealPlan, MealPlanEntry
from app.models.user import User
from app.repositories import pantry as pantry_repository
from app.repositories import planner as planner_repository
from app.repositories import recipes as recipe_repository
from app.schemas.domain import (
    MealPlanEntryInput,
    MealPlanEntryOut,
    MealPlanOut,
    MealPlanPreviewRequest,
    MealPlanSaveRequest,
    PlanDayOut,
    ShortageOut,
)
from app.services.domain_units import to_base_quantity
from app.services.idempotency import run_once


async def _simulate(
    session: AsyncSession,
    user: User,
    start_date: date,
    horizon_days: int,
    entries: list[MealPlanEntryInput],
) -> list[PlanDayOut]:
    end_date = start_date + timedelta(days=horizon_days)
    recipe_ids = {entry.recipe_id for entry in entries}
    recipes = {}
    for recipe_id in recipe_ids:
        recipe = await recipe_repository.get_recipe(session, recipe_id)
        if recipe is None:
            raise NotFoundError("Resep tidak ditemukan")
        recipes[recipe_id] = recipe
    for entry in entries:
        if entry.entry_date < start_date or entry.entry_date >= end_date:
            raise AppError("Tanggal menu berada di luar horizon rencana")

    pantry_rows = await pantry_repository.list_for_user(session, user.id)
    remaining = {row.ingredient_id: row.quantity_base for row in pantry_rows}
    by_date: dict[date, list[MealPlanEntryInput]] = defaultdict(list)
    for entry in entries:
        by_date[entry.entry_date].append(entry)

    result: list[PlanDayOut] = []
    for offset in range(horizon_days):
        day = start_date + timedelta(days=offset)
        required: dict[UUID, Decimal] = defaultdict(Decimal)
        names: dict[UUID, str] = {}
        units: dict[UUID, str] = {}
        for entry in by_date.get(day, []):
            recipe = recipes[entry.recipe_id]
            rows = await recipe_repository.recipe_ingredients(session, recipe.id)
            scale = Decimal(entry.servings) / Decimal(recipe.servings)
            for recipe_ingredient, ingredient in rows:
                amount, _ = await to_base_quantity(
                    session,
                    ingredient,
                    recipe_ingredient.quantity,
                    recipe_ingredient.unit,
                )
                required[ingredient.id] += amount * scale
                names[ingredient.id] = ingredient.name
                units[ingredient.id] = ingredient.base_unit
        shortages: list[ShortageOut] = []
        for ingredient_id, needed in required.items():
            available = remaining.get(ingredient_id, Decimal(0))
            if available < needed:
                shortages.append(
                    ShortageOut(
                        ingredient_id=ingredient_id,
                        name=names[ingredient_id],
                        needed=needed,
                        available=available,
                        shortage=needed - available,
                        unit=units[ingredient_id],
                    )
                )
            remaining[ingredient_id] = max(Decimal(0), available - needed)
        result.append(
            PlanDayOut(
                entry_date=day,
                recipe_ids=[entry.recipe_id for entry in by_date.get(day, [])],
                needs_restock=bool(shortages),
                shortages=shortages,
            )
        )
    return result


async def preview_plan(
    session: AsyncSession, user: User, data: MealPlanPreviewRequest
) -> list[PlanDayOut]:
    return await _simulate(
        session, user, data.start_date, data.horizon_days, data.entries
    )


def _entries_in(entries: list[MealPlanEntry]) -> list[MealPlanEntryInput]:
    return [
        MealPlanEntryInput(
            entry_date=entry.entry_date,
            recipe_id=entry.recipe_id,
            servings=entry.servings,
        )
        for entry in entries
    ]


async def _plan_out(session: AsyncSession, user: User, plan: MealPlan) -> MealPlanOut:
    entries = await planner_repository.entries_for_plan(session, plan.id)
    inputs = _entries_in(entries)
    simulation = await _simulate(
        session, user, plan.start_date, plan.horizon_days, inputs
    )
    return MealPlanOut(
        id=plan.id,
        name=plan.name,
        start_date=plan.start_date,
        horizon_days=plan.horizon_days,
        status=plan.status,
        entries=[
            MealPlanEntryOut(
                id=entry.id,
                entry_date=entry.entry_date,
                recipe_id=entry.recipe_id,
                servings=entry.servings,
            )
            for entry in entries
        ],
        simulation=simulation,
    )


async def list_plans(session: AsyncSession, user: User) -> list[MealPlanOut]:
    plans = await planner_repository.list_for_user(session, user.id)
    return [await _plan_out(session, user, plan) for plan in plans]


async def get_plan(
    session: AsyncSession, user: User, plan_id: UUID
) -> MealPlanOut:
    plan = await planner_repository.get_plan_for_user(session, user.id, plan_id)
    if plan is None:
        raise NotFoundError("Rencana tidak ditemukan")
    return await _plan_out(session, user, plan)


async def _apply_save_plan(
    session: AsyncSession,
    user: User,
    data: MealPlanSaveRequest,
    plan_id: UUID | None,
    client_request_id: str | None,
) -> MealPlan:
    await _simulate(session, user, data.start_date, data.horizon_days, data.entries)
    plan = None
    if plan_id is not None:
        plan = await planner_repository.get_plan_for_user(session, user.id, plan_id)
        if plan is None:
            raise NotFoundError("Rencana tidak ditemukan")
    if plan is None:
        plan = MealPlan(
            user_id=user.id,
            name=data.name,
            start_date=data.start_date,
            horizon_days=data.horizon_days,
            status=data.status,
            client_request_id=client_request_id,
        )
        session.add(plan)
        await session.flush()
    else:
        plan.start_date = data.start_date
        plan.horizon_days = data.horizon_days
        if "name" in data.model_fields_set:
            plan.name = data.name
        if "status" in data.model_fields_set:
            plan.status = data.status
        plan.client_request_id = client_request_id

    existing = await planner_repository.entries_for_plan(session, plan.id)
    keyed = {(entry.entry_date, entry.recipe_id): entry for entry in existing}
    requested = {(entry.entry_date, entry.recipe_id): entry for entry in data.entries}
    for key, current in keyed.items():
        requested_entry = requested.get(key)
        if requested_entry is None:
            await session.delete(current)
        else:
            current.servings = requested_entry.servings
    for key, requested_entry in requested.items():
        if key not in keyed:
            session.add(
                MealPlanEntry(
                    meal_plan_id=plan.id,
                    entry_date=requested_entry.entry_date,
                    recipe_id=requested_entry.recipe_id,
                    servings=requested_entry.servings,
                )
            )
    await session.flush()
    return plan


async def save_plan(
    session: AsyncSession,
    user: User,
    data: MealPlanSaveRequest,
    plan_id: UUID | None = None,
    client_request_id: str | None = None,
) -> MealPlanOut:
    plan = await run_once(
        session,
        client_request_id,
        (
            (lambda: planner_repository.get_plan_by_client_request(
                session, user.id, client_request_id
            ))
            if client_request_id is not None
            else None
        ),
        lambda: _apply_save_plan(session, user, data, plan_id, client_request_id),
    )
    await session.commit()
    await session.refresh(plan)
    return await _plan_out(session, user, plan)


async def delete_plan(
    session: AsyncSession,
    user: User,
    plan_id: UUID,
    client_request_id: str | None = None,
) -> None:
    plan = await planner_repository.get_plan_for_user(session, user.id, plan_id)
    if plan is None:
        if client_request_id is not None:
            return
        raise NotFoundError("Rencana tidak ditemukan")
    await session.delete(plan)
    await session.commit()
