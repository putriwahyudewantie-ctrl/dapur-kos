from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_session
from app.core.deps import AuthContext, get_auth_context, get_client_request_id
from app.schemas.domain import CookedLogCreate, CookedLogOut
from app.services import cooked as cooked_service

router = APIRouter(prefix="/cooked-logs", tags=["cooked-logs"])


@router.get("", response_model=list[CookedLogOut])
async def list_cooked_logs(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> list[CookedLogOut]:
    return await cooked_service.list_logs(session, auth.user)


@router.post("", response_model=CookedLogOut, status_code=status.HTTP_201_CREATED)
async def create_cooked_log(
    body: CookedLogCreate,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    request_id: Annotated[str | None, Depends(get_client_request_id)] = None,
) -> CookedLogOut:
    return await cooked_service.create_log(
        session, auth.user, body, client_request_id=request_id
    )


@router.post("/{log_id}/undo", response_model=CookedLogOut)
async def undo_cooked_log(
    log_id: UUID,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    request_id: Annotated[str | None, Depends(get_client_request_id)] = None,
) -> CookedLogOut:
    return await cooked_service.undo_log(
        session, auth.user, log_id, client_request_id=request_id
    )
