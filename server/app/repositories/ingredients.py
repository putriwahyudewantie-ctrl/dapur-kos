from uuid import UUID

from sqlalchemy import func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.ingredient import Ingredient, IngredientAlias, IngredientConversion


async def list_visible(
    session: AsyncSession, user_id: UUID, query: str | None = None, limit: int = 100
) -> list[Ingredient]:
    statement = select(Ingredient).where(
        or_(Ingredient.owner_id.is_(None), Ingredient.owner_id == user_id)
    )
    if query:
        pattern = f"%{query.strip().lower()}%"
        alias_ingredient_ids = select(IngredientAlias.ingredient_id).where(
            func.lower(IngredientAlias.alias).like(pattern)
        )
        statement = statement.where(
            or_(
                func.lower(Ingredient.name).like(pattern),
                Ingredient.id.in_(alias_ingredient_ids),
            )
        )
    return list(
        (
            await session.scalars(
                statement.order_by(Ingredient.owner_id.is_not(None), Ingredient.name)
                .limit(limit)
            )
        ).all()
    )


async def find_visible_by_name(
    session: AsyncSession, user_id: UUID, name: str
) -> Ingredient | None:
    normalized = name.strip().lower()
    return await session.scalar(
        select(Ingredient)
        .outerjoin(IngredientAlias, IngredientAlias.ingredient_id == Ingredient.id)
        .where(
            or_(Ingredient.owner_id.is_(None), Ingredient.owner_id == user_id),
            or_(
                func.lower(Ingredient.name) == normalized,
                func.lower(IngredientAlias.alias) == normalized,
            ),
        )
        .order_by(Ingredient.owner_id.is_not(None))
        .limit(1)
    )


async def find_personal_by_name(
    session: AsyncSession, user_id: UUID, name: str
) -> Ingredient | None:
    return await session.scalar(
        select(Ingredient).where(
            Ingredient.owner_id == user_id,
            func.lower(Ingredient.name) == name.strip().lower(),
        )
    )


async def get_visible(
    session: AsyncSession, user_id: UUID, ingredient_id: UUID
) -> Ingredient | None:
    return await session.scalar(
        select(Ingredient).where(
            Ingredient.id == ingredient_id,
            or_(Ingredient.owner_id.is_(None), Ingredient.owner_id == user_id),
        )
    )


async def conversion_factor(
    session: AsyncSession, ingredient_id: UUID, from_unit: str, to_unit: str
):
    specific = await session.scalar(
        select(IngredientConversion.factor).where(
            IngredientConversion.ingredient_id == ingredient_id,
            IngredientConversion.from_unit == from_unit,
            IngredientConversion.to_unit == to_unit,
        )
    )
    if specific is not None:
        return specific
    return await session.scalar(
        select(IngredientConversion.factor).where(
            IngredientConversion.ingredient_id.is_(None),
            IngredientConversion.from_unit == from_unit,
            IngredientConversion.to_unit == to_unit,
        )
    )
