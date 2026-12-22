import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from decimal import Decimal

from sqlalchemy import delete, exists, func, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import NotFoundError
from app.models.recipe import Recipe, RecipeFavorite
from app.models.pantry import PantryItem
from app.models.user import User
from app.repositories import pantry as pantry_repository
from app.repositories import recipes as recipe_repository
from app.schemas.domain import (
    RecipeCardOut,
    RecipeImageOut,
    RecipeIngredientOut,
    RecipeStepOut,
)
from app.services.domain_units import to_base_quantity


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
    if favorite:
        await session.execute(
            insert(RecipeFavorite)
            .values(user_id=user.id, recipe_id=recipe.id)
            .on_conflict_do_nothing(
                index_elements=[RecipeFavorite.user_id, RecipeFavorite.recipe_id]
            )
        )
    else:
        await session.execute(
            delete(RecipeFavorite).where(
                RecipeFavorite.user_id == user.id,
                RecipeFavorite.recipe_id == recipe.id,
            )
        )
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


async def _recipe_card(
    session: AsyncSession,
    user_id: uuid.UUID,
    recipe: Recipe,
    pantry: dict[uuid.UUID, PantryItem],
    favorite_ids: set[uuid.UUID],
    favorite_count: int,
) -> RecipeCardOut:
    rows = await recipe_repository.recipe_ingredients(session, recipe.id)
    outputs: list[RecipeIngredientOut] = []
    available_count = 0
    expiring_count = 0
    missing: list[str] = []
    now = datetime.now(UTC)
    for recipe_ingredient, ingredient in rows:
        required_base, _ = await to_base_quantity(
            session, ingredient, recipe_ingredient.quantity, recipe_ingredient.unit
        )
        one_unit_base, _ = await to_base_quantity(
            session, ingredient, Decimal(1), recipe_ingredient.unit
        )
        stock = pantry.get(ingredient.id)
        available_base = stock.quantity_base if stock is not None else Decimal(0)
        has_enough = stock is not None and available_base >= required_base
        if has_enough:
            available_count += 1
            expiry = stock.exact_expiry
            if expiry is None and ingredient.shelf_life_days is not None:
                expiry = (stock.purchased_at or stock.created_at) + timedelta(
                    days=ingredient.shelf_life_days
                )
            if expiry is not None and expiry <= now + timedelta(days=3):
                expiring_count += 1
        else:
            missing.append(ingredient.name)
        outputs.append(
            RecipeIngredientOut(
                ingredient_id=ingredient.id,
                name=ingredient.name,
                quantity=recipe_ingredient.quantity,
                unit=recipe_ingredient.unit,
                available_quantity=(
                    available_base / one_unit_base if one_unit_base else Decimal(0)
                ),
                available_unit=recipe_ingredient.unit,
                available=has_enough,
            )
        )
    total = len(outputs)
    ratio = available_count / total if total else 0.0
    expiry_boost = min(0.1, expiring_count / total * 0.1) if total else 0.0
    steps = await recipe_repository.recipe_steps(session, recipe.id)
    images = await recipe_repository.recipe_images(session, recipe.id)
    return RecipeCardOut(
        id=recipe.id,
        title=recipe.title,
        servings=recipe.servings,
        source_reference=recipe.source_reference,
        favorite_count=favorite_count,
        is_favorite=recipe.id in favorite_ids,
        score=round(min(1.0, ratio + expiry_boost), 4),
        available_ingredients=available_count,
        total_ingredients=total,
        missing_ingredients=missing,
        ingredients=outputs,
        steps=[
            RecipeStepOut(position=step.position, instruction=step.instruction)
            for step in steps
        ],
        images=[
            RecipeImageOut(
                url=image.url,
                alt_text=image.alt_text,
                position=image.position,
                is_primary=image.is_primary,
            )
            for image in images
        ],
    )


async def list_catalog(
    session: AsyncSession,
    user: User,
    offset: int = 0,
    limit: int = 50,
    recommended: bool = False,
) -> list[RecipeCardOut]:
    recipes = await recipe_repository.list_recipes(session, offset, limit)
    ids = [recipe.id for recipe in recipes]
    favorite_ids = await recipe_repository.favorite_ids(session, user.id, ids)
    counts = await recipe_repository.favorite_counts(session, ids)
    pantry_items = await pantry_repository.list_for_user(session, user.id, False)
    pantry = {item.ingredient_id: item for item in pantry_items}
    results = [
        await _recipe_card(
            session,
            user.id,
            recipe,
            pantry,
            favorite_ids,
            counts.get(recipe.id, 0),
        )
        for recipe in recipes
    ]
    if recommended:
        results.sort(key=lambda item: (-item.score, item.title.casefold(), str(item.id)))
    return results


async def get_recipe_card(
    session: AsyncSession, user: User, recipe_id: uuid.UUID
) -> RecipeCardOut:
    recipe = await _get_recipe(session, recipe_id)
    favorite_ids = await recipe_repository.favorite_ids(session, user.id, [recipe_id])
    counts = await recipe_repository.favorite_counts(session, [recipe_id])
    pantry_items = await pantry_repository.list_for_user(session, user.id, False)
    pantry = {item.ingredient_id: item for item in pantry_items}
    return await _recipe_card(
        session,
        user.id,
        recipe,
        pantry,
        favorite_ids,
        counts.get(recipe.id, 0),
    )
