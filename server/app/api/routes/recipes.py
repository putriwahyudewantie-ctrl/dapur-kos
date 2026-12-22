from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_session
from app.core.deps import AuthContext, get_auth_context
from app.schemas.recipe import RecipeOut
from app.services import recipe as recipe_service
from app.services.recipe import FavoriteRecipeView

router = APIRouter(prefix="/recipes", tags=["recipes"])


def recipe_out(view: FavoriteRecipeView) -> RecipeOut:
    return RecipeOut(
        id=view.recipe.id,
        title=view.recipe.title,
        servings=view.recipe.servings,
        source_reference=view.recipe.source_reference,
        favorite_count=view.favorite_count,
        is_favorite=view.is_favorite,
    )


@router.get("/featured", response_model=RecipeOut)
async def get_featured_recipe(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> RecipeOut:
    return recipe_out(await recipe_service.featured_recipe(session, auth.user))


@router.get("/favorites", response_model=list[RecipeOut])
async def get_favorite_recipes(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> list[RecipeOut]:
    views = await recipe_service.list_favorites(session, auth.user)
    return [recipe_out(view) for view in views]


@router.put("/{recipe_id}/favorite", response_model=RecipeOut)
async def add_favorite(
    recipe_id: UUID,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> RecipeOut:
    return recipe_out(
        await recipe_service.set_favorite(session, auth.user, recipe_id, True)
    )


@router.delete("/{recipe_id}/favorite", response_model=RecipeOut)
async def remove_favorite(
    recipe_id: UUID,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> RecipeOut:
    return recipe_out(
        await recipe_service.set_favorite(session, auth.user, recipe_id, False)
    )
