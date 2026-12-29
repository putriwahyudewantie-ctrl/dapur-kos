from typing import Annotated, Literal
from uuid import UUID

from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_session
from app.core.deps import (
    AuthContext,
    get_auth_context,
    get_client_request_id,
    get_optional_auth_context,
)
from app.schemas.domain import IngredientOut, PantryCreate, PantryOut, PantryUpdate
from app.services import pantry as pantry_service

router = APIRouter(tags=["pantry"])


@router.get("/ingredients", response_model=list[IngredientOut])
async def list_ingredients(
    auth: Annotated[AuthContext | None, Depends(get_optional_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    q: str | None = Query(default=None, max_length=120),
) -> list[IngredientOut]:
    return await pantry_service.list_ingredients(
        session, auth.user if auth is not None else None, q
    )


@router.get("/pantry", response_model=list[PantryOut])
async def list_pantry(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    status_filter: Annotated[
        Literal["habis", "tersedia"] | None, Query(alias="status")
    ] = None,
    offset: int = Query(default=0, ge=0),
    limit: int = Query(default=100, ge=1, le=200),
) -> list[PantryOut]:
    return await pantry_service.list_pantry(
        session, auth.user, status_filter, offset, limit
    )


@router.post("/pantry", response_model=PantryOut, status_code=status.HTTP_201_CREATED)
async def add_pantry_item(
    body: PantryCreate,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    request_id: Annotated[str | None, Depends(get_client_request_id)] = None,
) -> PantryOut:
    return await pantry_service.add_pantry_item(
        session, auth.user, body, request_id
    )


@router.patch("/pantry/{item_id}", response_model=PantryOut)
async def update_pantry_item(
    item_id: UUID,
    body: PantryUpdate,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    request_id: Annotated[str | None, Depends(get_client_request_id)] = None,
) -> PantryOut:
    return await pantry_service.update_pantry_item(
        session, auth.user, item_id, body, request_id
    )


@router.delete("/pantry/{item_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_pantry_item(
    item_id: UUID,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    request_id: Annotated[str | None, Depends(get_client_request_id)] = None,
) -> Response:
    await pantry_service.delete_pantry_item(
        session, auth.user, item_id, request_id
    )
    return Response(status_code=status.HTTP_204_NO_CONTENT)
