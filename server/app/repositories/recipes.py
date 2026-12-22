from uuid import UUID

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.ingredient import Ingredient, IngredientImage
from app.models.recipe import (
    Recipe,
    RecipeFavorite,
    RecipeImage,
    RecipeIngredient,
    RecipeStep,
)


async def list_recipes(
    session: AsyncSession, offset: int = 0, limit: int = 100
) -> list[Recipe]:
    return list(
        (
            await session.scalars(
                select(Recipe)
                .order_by(Recipe.created_at, Recipe.id)
                .offset(offset)
                .limit(limit)
            )
        ).all()
    )


async def get_recipe(session: AsyncSession, recipe_id: UUID) -> Recipe | None:
    return await session.get(Recipe, recipe_id)


async def recipe_ingredients(
    session: AsyncSession, recipe_id: UUID
) -> list[tuple[RecipeIngredient, Ingredient]]:
    rows = await session.execute(
        select(RecipeIngredient, Ingredient)
        .join(Ingredient, Ingredient.id == RecipeIngredient.ingredient_id)
        .where(RecipeIngredient.recipe_id == recipe_id, Ingredient.owner_id.is_(None))
        .order_by(Ingredient.name)
    )
    return list(rows.all())


async def recipe_steps(session: AsyncSession, recipe_id: UUID) -> list[RecipeStep]:
    return list(
        (
            await session.scalars(
                select(RecipeStep)
                .where(RecipeStep.recipe_id == recipe_id)
                .order_by(RecipeStep.position)
            )
        ).all()
    )


async def recipe_images(session: AsyncSession, recipe_id: UUID) -> list[RecipeImage]:
    return list(
        (
            await session.scalars(
                select(RecipeImage)
                .where(RecipeImage.recipe_id == recipe_id)
                .order_by(RecipeImage.is_primary.desc(), RecipeImage.position)
            )
        ).all()
    )


async def ingredient_images(
    session: AsyncSession, ingredient_id: UUID
) -> list[IngredientImage]:
    return list(
        (
            await session.scalars(
                select(IngredientImage)
                .where(IngredientImage.ingredient_id == ingredient_id)
                .order_by(IngredientImage.is_primary.desc(), IngredientImage.position)
            )
        ).all()
    )


async def favorite_ids(
    session: AsyncSession, user_id: UUID, recipe_ids: list[UUID] | None = None
) -> set[UUID]:
    if recipe_ids == []:
        return set()
    statement = select(RecipeFavorite.recipe_id).where(RecipeFavorite.user_id == user_id)
    if recipe_ids is not None:
        statement = statement.where(RecipeFavorite.recipe_id.in_(recipe_ids))
    return set(
        (
            await session.scalars(statement.limit(500))
        ).all()
    )


async def favorite_counts(
    session: AsyncSession, recipe_ids: list[UUID]
) -> dict[UUID, int]:
    if not recipe_ids:
        return {}
    rows = await session.execute(
        select(RecipeFavorite.recipe_id, func.count())
        .where(RecipeFavorite.recipe_id.in_(recipe_ids))
        .group_by(RecipeFavorite.recipe_id)
    )
    return {recipe_id: int(count) for recipe_id, count in rows.all()}
