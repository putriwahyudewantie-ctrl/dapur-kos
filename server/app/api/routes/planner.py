from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Response, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_session
from app.core.deps import AuthContext, get_auth_context, get_client_request_id
from app.schemas.domain import (
    MealPlanOut,
    MealPlanPreviewRequest,
    MealPlanSaveRequest,
    PlanDayOut,
)
from app.services import planner as planner_service

router = APIRouter(prefix="/meal-plans", tags=["meal-plans"])


@router.post("/preview", response_model=list[PlanDayOut])
async def preview_plan(
    body: MealPlanPreviewRequest,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> list[PlanDayOut]:
    return await planner_service.preview_plan(session, auth.user, body)


@router.get("", response_model=list[MealPlanOut])
async def list_plans(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> list[MealPlanOut]:
    return await planner_service.list_plans(session, auth.user)


@router.post("", response_model=MealPlanOut, status_code=status.HTTP_201_CREATED)
async def create_plan(
    body: MealPlanSaveRequest,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    request_id: Annotated[str | None, Depends(get_client_request_id)] = None,
) -> MealPlanOut:
    return await planner_service.save_plan(
        session, auth.user, body, client_request_id=request_id
    )


@router.get("/{plan_id}", response_model=MealPlanOut)
async def get_plan(
    plan_id: UUID,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> MealPlanOut:
    return await planner_service.get_plan(session, auth.user, plan_id)


@router.put("/{plan_id}", response_model=MealPlanOut)
async def update_plan(
    plan_id: UUID,
    body: MealPlanSaveRequest,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    request_id: Annotated[str | None, Depends(get_client_request_id)] = None,
) -> MealPlanOut:
    return await planner_service.save_plan(
        session, auth.user, body, plan_id, client_request_id=request_id
    )


@router.delete("/{plan_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_plan(
    plan_id: UUID,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    request_id: Annotated[str | None, Depends(get_client_request_id)] = None,
) -> Response:
    await planner_service.delete_plan(
        session, auth.user, plan_id, client_request_id=request_id
    )
    return Response(status_code=status.HTTP_204_NO_CONTENT)
