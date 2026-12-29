from uuid import UUID

from sqlalchemy import func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.ingredient import Ingredient, IngredientAlias, IngredientConversion


def canonical_key(value: str) -> str:
    return "".join(value.strip().lower().split())


def _canonical_sql(column):
    return func.regexp_replace(func.lower(column), r"\s+", "", "g")


async def list_visible(
    session: AsyncSession,
    user_id: UUID | None,
    query: str | None = None,
    limit: int = 100,
) -> list[Ingredient]:
    visibility = (
        Ingredient.owner_id.is_(None)
        if user_id is None
        else or_(Ingredient.owner_id.is_(None), Ingredient.owner_id == user_id)
    )
    statement = select(Ingredient).where(visibility)
    if query:
        pattern = f"%{canonical_key(query)}%"
        alias_ingredient_ids = select(IngredientAlias.ingredient_id).where(
            _canonical_sql(IngredientAlias.alias).like(pattern)
        )
        statement = statement.where(
            or_(
                _canonical_sql(Ingredient.name).like(pattern),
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
    normalized = canonical_key(name)
    return await session.scalar(
        select(Ingredient)
        .outerjoin(IngredientAlias, IngredientAlias.ingredient_id == Ingredient.id)
        .where(
            or_(Ingredient.owner_id.is_(None), Ingredient.owner_id == user_id),
            or_(
                _canonical_sql(Ingredient.name) == normalized,
                _canonical_sql(IngredientAlias.alias) == normalized,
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
            _canonical_sql(Ingredient.name) == canonical_key(name),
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


async def list_conversions_for_ingredients(
    session: AsyncSession, ingredient_ids: list[UUID]
) -> list[IngredientConversion]:
    conditions = [IngredientConversion.ingredient_id.is_(None)]
    if ingredient_ids:
        conditions.append(IngredientConversion.ingredient_id.in_(ingredient_ids))
    return list(
        (
            await session.scalars(
                select(IngredientConversion)
                .where(or_(*conditions))
                .order_by(
                    IngredientConversion.ingredient_id.is_(None),
                    IngredientConversion.from_unit,
                )
            )
        ).all()
    )
