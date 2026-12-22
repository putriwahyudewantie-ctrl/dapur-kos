from uuid import UUID

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.user import User
from app.models.user_preference import UserPreference


async def find_by_email(session: AsyncSession, email: str) -> User | None:
    return await session.scalar(select(User).where(User.email == email))


async def preference_for_user(
    session: AsyncSession, user_id: UUID
) -> UserPreference | None:
    return await session.scalar(
        select(UserPreference).where(UserPreference.user_id == user_id)
    )
