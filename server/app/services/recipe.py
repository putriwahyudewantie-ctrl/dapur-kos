import uuid
from dataclasses import dataclass

from sqlalchemy import exists, func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import NotFoundError
from app.models.recipe import Recipe, RecipeFavorite
from app.models.user import User


@dataclass
class FavoriteRecipeView:
    recipe: Recipe
    favorite_count: int
    is_favorite: bool


async def _get_recipe(session: AsyncSession, recipe_id: uuid.UUID) -> Recipe:
    recipe = await session.get(Recipe, recipe_id)
    if recipe is None:
        raise NotFoundError("Resep tidak ditemukan")
    return recipe


async def _favorite_count(session: AsyncSession, recipe_id: uuid.UUID) -> int:
    count = await session.scalar(
        select(func.count())
        .select_from(RecipeFavorite)
        .where(RecipeFavorite.recipe_id == recipe_id)
    )
    return int(count or 0)


async def _is_favorite(
    session: AsyncSession, user_id: uuid.UUID, recipe_id: uuid.UUID
) -> bool:
    found = await session.scalar(
        select(
            exists().where(
                RecipeFavorite.user_id == user_id,
                RecipeFavorite.recipe_id == recipe_id,
            )
        )
    )
    return bool(found)


async def _view(
    session: AsyncSession, user_id: uuid.UUID, recipe: Recipe
) -> FavoriteRecipeView:
    return FavoriteRecipeView(
        recipe=recipe,
        favorite_count=await _favorite_count(session, recipe.id),
        is_favorite=await _is_favorite(session, user_id, recipe.id),
    )


async def set_favorite(
    session: AsyncSession, user: User, recipe_id: uuid.UUID, favorite: bool
) -> FavoriteRecipeView:
    recipe = await _get_recipe(session, recipe_id)
    existing = await session.scalar(
        select(RecipeFavorite).where(
            RecipeFavorite.user_id == user.id,
            RecipeFavorite.recipe_id == recipe.id,
        )
    )
    if favorite and existing is None:
        session.add(RecipeFavorite(user_id=user.id, recipe_id=recipe.id))
    elif not favorite and existing is not None:
        await session.delete(existing)
    await session.commit()
    return await _view(session, user.id, recipe)


async def list_favorites(
    session: AsyncSession, user: User
) -> list[FavoriteRecipeView]:
    recipes = (
        await session.scalars(
            select(Recipe)
            .join(RecipeFavorite, RecipeFavorite.recipe_id == Recipe.id)
            .where(RecipeFavorite.user_id == user.id)
            .order_by(RecipeFavorite.created_at, Recipe.id)
            .limit(100)
        )
    ).all()
    return [await _view(session, user.id, recipe) for recipe in recipes]


async def featured_recipe(
    session: AsyncSession, user: User
) -> FavoriteRecipeView:
    count = func.count(RecipeFavorite.id).label("favorite_count")
    row = (
        await session.execute(
            select(Recipe, count)
            .outerjoin(RecipeFavorite, RecipeFavorite.recipe_id == Recipe.id)
            .group_by(Recipe.id)
            .order_by(count.desc(), Recipe.created_at, Recipe.id)
            .limit(1)
        )
    ).first()
    if row is None:
        raise NotFoundError("Belum ada resep")
    recipe = row[0]
    return await _view(session, user.id, recipe)
