from typing import Annotated

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_session
from app.core.deps import AuthContext, get_auth_context
from app.schemas.domain import PreferenceOut, PreferenceUpdate, ProfileOut, ProfileUpdate
from app.services import profile as profile_service

router = APIRouter(prefix="/users", tags=["users"])


@router.get("/me", response_model=ProfileOut)
async def get_profile(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
) -> ProfileOut:
    return profile_service.profile_out(auth.user)


@router.patch("/me", response_model=ProfileOut)
async def update_profile(
    body: ProfileUpdate,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> ProfileOut:
    return await profile_service.update_profile(session, auth.user, body)


@router.get("/me/preferences", response_model=PreferenceOut)
async def get_preferences(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> PreferenceOut:
    return await profile_service.get_preferences(session, auth.user)


@router.patch("/me/preferences", response_model=PreferenceOut)
async def update_preferences(
    body: PreferenceUpdate,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> PreferenceOut:
    return await profile_service.update_preferences(session, auth.user, body)
