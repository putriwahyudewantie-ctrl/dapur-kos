from dataclasses import dataclass
from typing import Annotated
from uuid import UUID

from fastapi import Depends, Header
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import TypeAdapter, ValidationError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_session
from app.core.exceptions import InvalidClientRequestIdError, UnauthorizedError
from app.models.auth import AuthSession
from app.models.user import User
from app.services.auth import resolve_session

bearer_scheme = HTTPBearer(auto_error=False)


@dataclass
class AuthContext:
    session: AuthSession
    user: User


async def get_auth_context(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer_scheme)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> AuthContext:
    if credentials is None or credentials.scheme.lower() != "bearer":
        raise UnauthorizedError()
    resolved = await resolve_session(session, credentials.credentials)
    if resolved is None:
        raise UnauthorizedError()
    session_row, user = resolved
    return AuthContext(session=session_row, user=user)


async def get_optional_auth_context(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer_scheme)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> AuthContext | None:
    if credentials is None:
        return None
    if credentials.scheme.lower() != "bearer":
        raise UnauthorizedError()
    resolved = await resolve_session(session, credentials.credentials)
    if resolved is None:
        raise UnauthorizedError()
    session_row, user = resolved
    return AuthContext(session=session_row, user=user)


async def get_client_request_id(
    value: Annotated[str | None, Header(alias="X-Client-Request-Id")] = None,
) -> str | None:
    if value is None:
        return None
    try:
        return str(TypeAdapter(UUID).validate_python(value.strip()))
    except ValidationError as exc:
        raise InvalidClientRequestIdError() from exc
