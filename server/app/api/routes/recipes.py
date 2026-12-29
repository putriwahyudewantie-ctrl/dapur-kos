from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_session
from app.core.deps import (
    AuthContext,
    get_auth_context,
    get_optional_auth_context,
)
from app.schemas.recipe import RecipeOut
from app.schemas.domain import RecipeCardOut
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
    auth: Annotated[AuthContext | None, Depends(get_optional_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> RecipeOut:
    return recipe_out(
        await recipe_service.featured_recipe(
            session, auth.user if auth is not None else None
        )
    )


@router.get("", response_model=list[RecipeCardOut])
async def list_recipes(
    auth: Annotated[AuthContext | None, Depends(get_optional_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    offset: int = Query(default=0, ge=0),
    limit: int = Query(default=50, ge=1, le=100),
) -> list[RecipeCardOut]:
    return await recipe_service.list_catalog(
        session, auth.user if auth is not None else None, offset, limit
    )


@router.get("/recommendations", response_model=list[RecipeCardOut])
async def list_recommendations(
    auth: Annotated[AuthContext | None, Depends(get_optional_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    limit: int = Query(default=50, ge=1, le=100),
) -> list[RecipeCardOut]:
    return await recipe_service.list_catalog(
        session,
        auth.user if auth is not None else None,
        offset=0,
        limit=limit,
        recommended=True,
    )


@router.get("/favorites", response_model=list[RecipeOut])
async def get_favorite_recipes(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> list[RecipeOut]:
    views = await recipe_service.list_favorites(session, auth.user)
    return [recipe_out(view) for view in views]


@router.get("/{recipe_id}", response_model=RecipeCardOut)
async def get_recipe(
    recipe_id: UUID,
    auth: Annotated[AuthContext | None, Depends(get_optional_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> RecipeCardOut:
    return await recipe_service.get_recipe_card(
        session, auth.user if auth is not None else None, recipe_id
    )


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
