from dataclasses import dataclass
from typing import Annotated

from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_session
from app.core.exceptions import UnauthorizedError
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
