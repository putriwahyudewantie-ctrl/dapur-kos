import asyncio
from decimal import Decimal

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_sessionmaker
from app.models.ingredient import (
    Ingredient,
    IngredientAlias,
    IngredientConversion,
)
from app.models.recipe import Recipe, RecipeIngredient, RecipeStep
from app.seed_data.catalog import CONVERSIONS, INGREDIENTS, RECIPES


async def _seed_ingredient(session: AsyncSession, row: dict) -> Ingredient:
    ingredient = await session.scalar(
        select(Ingredient).where(
            Ingredient.owner_id.is_(None), Ingredient.name == row["name"]
        )
    )
    if ingredient is None:
        ingredient = Ingredient(
            name=row["name"],
            base_unit=row["base_unit"],
            shelf_life_days=row["shelf_life_days"],
        )
        session.add(ingredient)
        await session.flush()
    for alias in row["aliases"]:
        exists = await session.scalar(
            select(IngredientAlias.id).where(
                IngredientAlias.ingredient_id == ingredient.id,
                IngredientAlias.alias == alias,
            )
        )
        if exists is None:
            session.add(IngredientAlias(ingredient_id=ingredient.id, alias=alias))
    return ingredient


async def _seed_conversion(
    session: AsyncSession,
    ingredient_id,
    from_unit: str,
    to_unit: str,
    factor: Decimal,
) -> None:
    condition = (
        IngredientConversion.ingredient_id.is_(None)
        if ingredient_id is None
        else IngredientConversion.ingredient_id == ingredient_id
    )
    exists = await session.scalar(
        select(IngredientConversion.id).where(
            condition,
            IngredientConversion.from_unit == from_unit,
            IngredientConversion.to_unit == to_unit,
        )
    )
    if exists is None:
        session.add(
            IngredientConversion(
                ingredient_id=ingredient_id,
                from_unit=from_unit,
                to_unit=to_unit,
                factor=factor,
            )
        )


async def _seed_recipe(
    session: AsyncSession,
    row: dict,
    ingredients: dict[str, Ingredient],
) -> None:
    exists = await session.scalar(select(Recipe.id).where(Recipe.title == row["title"]))
    if exists is not None:
        return
    recipe = Recipe(title=row["title"], servings=row["servings"])
    session.add(recipe)
    await session.flush()
    for name, quantity, unit in row["ingredients"]:
        session.add(
            RecipeIngredient(
                recipe_id=recipe.id,
                ingredient_id=ingredients[name].id,
                quantity=Decimal(quantity),
                unit=unit,
            )
        )
    for position, instruction in enumerate(row["steps"], start=1):
        session.add(
            RecipeStep(
                recipe_id=recipe.id,
                position=position,
                instruction=instruction,
            )
        )


async def seed(session: AsyncSession) -> None:
    ingredients: dict[str, Ingredient] = {}
    for row in INGREDIENTS:
        ingredients[row["name"]] = await _seed_ingredient(session, row)
    for row in CONVERSIONS:
        ingredient = ingredients[row["ingredient"]] if row["ingredient"] else None
        await _seed_conversion(
            session,
            ingredient.id if ingredient else None,
            row["from_unit"],
            row["to_unit"],
            Decimal(row["factor"]),
        )
    for row in RECIPES:
        await _seed_recipe(session, row, ingredients)
    await session.commit()


async def main() -> None:
    async with get_sessionmaker()() as session:
        await seed(session)


if __name__ == "__main__":
    asyncio.run(main())
