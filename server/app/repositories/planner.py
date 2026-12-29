from uuid import UUID

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.planner import CookedLog, CookedLogItem, MealPlan, MealPlanEntry


async def list_for_user(
    session: AsyncSession, user_id: UUID, limit: int = 50
) -> list[MealPlan]:
    return list(
        (
            await session.scalars(
                select(MealPlan)
                .where(MealPlan.user_id == user_id)
                .order_by(MealPlan.created_at.desc(), MealPlan.id)
                .limit(limit)
            )
        ).all()
    )


async def get_plan_for_user(
    session: AsyncSession, user_id: UUID, plan_id: UUID
) -> MealPlan | None:
    return await session.scalar(
        select(MealPlan).where(MealPlan.id == plan_id, MealPlan.user_id == user_id)
    )


async def get_plan_by_client_request(
    session: AsyncSession, user_id: UUID, request_id: str
) -> MealPlan | None:
    return await session.scalar(
        select(MealPlan).where(
            MealPlan.user_id == user_id,
            MealPlan.client_request_id == request_id,
        )
    )


async def get_log_by_client_request(
    session: AsyncSession, user_id: UUID, request_id: str
) -> CookedLog | None:
    return await session.scalar(
        select(CookedLog).where(
            CookedLog.user_id == user_id,
            CookedLog.client_request_id == request_id,
        )
    )


async def entries_for_plan(
    session: AsyncSession, plan_id: UUID
) -> list[MealPlanEntry]:
    return list(
        (
            await session.scalars(
                select(MealPlanEntry)
                .where(MealPlanEntry.meal_plan_id == plan_id)
                .order_by(MealPlanEntry.entry_date, MealPlanEntry.id)
            )
        ).all()
    )


async def get_entry(session: AsyncSession, entry_id: UUID) -> MealPlanEntry | None:
    return await session.get(MealPlanEntry, entry_id)


async def lock_entry(session: AsyncSession, entry_id: UUID) -> MealPlanEntry | None:
    return await session.scalar(
        select(MealPlanEntry)
        .where(MealPlanEntry.id == entry_id)
        .with_for_update()
    )


async def get_log_for_user(
    session: AsyncSession, user_id: UUID, log_id: UUID
) -> CookedLog | None:
    return await session.scalar(
        select(CookedLog).where(CookedLog.user_id == user_id, CookedLog.id == log_id)
    )


async def lock_log_for_user(
    session: AsyncSession, user_id: UUID, log_id: UUID
) -> CookedLog | None:
    return await session.scalar(
        select(CookedLog)
        .where(CookedLog.user_id == user_id, CookedLog.id == log_id)
        .with_for_update()
    )


async def get_log_for_entry(
    session: AsyncSession, user_id: UUID, entry_id: UUID
) -> CookedLog | None:
    return await session.scalar(
        select(CookedLog).where(
            CookedLog.user_id == user_id,
            CookedLog.meal_plan_entry_id == entry_id,
        )
    )


async def get_reversal(
    session: AsyncSession, original_log_id: UUID
) -> CookedLog | None:
    return await session.scalar(
        select(CookedLog).where(CookedLog.reversal_of_id == original_log_id)
    )


async def logs_for_user(
    session: AsyncSession, user_id: UUID, limit: int = 100
) -> list[CookedLog]:
    return list(
        (
            await session.scalars(
                select(CookedLog)
                .where(
                    CookedLog.user_id == user_id,
                    CookedLog.reversal_of_id.is_(None),
                )
                .order_by(CookedLog.cooked_at.desc(), CookedLog.id)
                .limit(limit)
            )
        ).all()
    )


async def items_for_log(session: AsyncSession, log_id: UUID) -> list[CookedLogItem]:
    return list(
        (
            await session.scalars(
                select(CookedLogItem)
                .where(CookedLogItem.cooked_log_id == log_id)
                .order_by(CookedLogItem.ingredient_name)
            )
        ).all()
    )
