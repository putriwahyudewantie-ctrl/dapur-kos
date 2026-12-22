from sqlalchemy import func, select

from app.models.ingredient import (
    Ingredient,
    IngredientAlias,
    IngredientConversion,
)
from app.models.recipe import Recipe, RecipeIngredient, RecipeStep
from app.seed import seed
from app.seed_data.catalog import INGREDIENTS, RECIPES


async def counts(db_session) -> dict[str, int]:
    result = {}
    for name, model in {
        "ingredients": Ingredient,
        "aliases": IngredientAlias,
        "conversions": IngredientConversion,
        "recipes": Recipe,
        "recipe_ingredients": RecipeIngredient,
        "steps": RecipeStep,
    }.items():
        result[name] = await db_session.scalar(select(func.count()).select_from(model))
    return result


async def test_seed_is_idempotent(db_session):
    await seed(db_session)
    first = await counts(db_session)

    await seed(db_session)
    second = await counts(db_session)

    assert first == second
    assert second["ingredients"] >= len(INGREDIENTS)
    assert second["recipes"] >= len(RECIPES)
    assert second["steps"] >= sum(len(r["steps"]) for r in RECIPES)
