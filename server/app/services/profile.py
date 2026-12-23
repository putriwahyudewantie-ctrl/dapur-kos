from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import EmailAlreadyRegisteredError
from app.models.user import User
from app.repositories import users as user_repository
from app.schemas.domain import ProfileOut, ProfileUpdate


def profile_out(user: User) -> ProfileOut:
    return ProfileOut(
        id=user.id,
        name=user.name,
        email=user.email,
        email_verified=user.email_verified,
    )


async def update_profile(
    session: AsyncSession, user: User, data: ProfileUpdate
) -> ProfileOut:
    if "name" in data.model_fields_set:
        user.name = data.name.strip() if data.name is not None else None
    if data.email is not None:
        email = data.email.strip().lower()
        existing = await user_repository.find_by_email(session, email)
        if existing is not None and existing.id != user.id:
            raise EmailAlreadyRegisteredError()
        if email != user.email:
            user.email = email
            user.email_verified_at = None
    await session.commit()
    await session.refresh(user)
    return profile_out(user)
