from uuid import UUID

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.ingredient import Ingredient
from app.models.pantry import PantryItem


async def list_for_user(
    session: AsyncSession,
    user_id: UUID,
    out_of_stock: bool | None = None,
    offset: int = 0,
    limit: int = 100,
) -> list[PantryItem]:
    statement = (
        select(PantryItem)
        .join(Ingredient, Ingredient.id == PantryItem.ingredient_id)
        .where(PantryItem.user_id == user_id)
    )
    if out_of_stock is True:
        statement = statement.where(PantryItem.quantity_base == 0)
    elif out_of_stock is False:
        statement = statement.where(PantryItem.quantity_base > 0)
    return list(
        (
            await session.scalars(
                statement.order_by(Ingredient.name, PantryItem.created_at)
                .offset(offset)
                .limit(limit)
            )
        ).all()
    )


async def get_for_user(
    session: AsyncSession, user_id: UUID, item_id: UUID
) -> PantryItem | None:
    return await session.scalar(
        select(PantryItem).where(
            PantryItem.id == item_id, PantryItem.user_id == user_id
        )
    )


async def get_for_ingredient(
    session: AsyncSession, user_id: UUID, ingredient_id: UUID
) -> PantryItem | None:
    return await session.scalar(
        select(PantryItem).where(
            PantryItem.user_id == user_id,
            PantryItem.ingredient_id == ingredient_id,
        )
    )


async def get_by_client_request(
    session: AsyncSession, user_id: UUID, request_id: str
) -> PantryItem | None:
    return await session.scalar(
        select(PantryItem).where(
            PantryItem.user_id == user_id,
            PantryItem.client_request_id == request_id,
        )
    )


async def lock_for_ingredients(
    session: AsyncSession, user_id: UUID, ingredient_ids: list[UUID]
) -> list[PantryItem]:
    if not ingredient_ids:
        return []
    return list(
        (
            await session.scalars(
                select(PantryItem)
                .where(
                    PantryItem.user_id == user_id,
                    PantryItem.ingredient_id.in_(ingredient_ids),
                )
                .with_for_update()
            )
        ).all()
    )
