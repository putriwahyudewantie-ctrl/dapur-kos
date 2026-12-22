from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import EmailAlreadyRegisteredError
from app.models.user import User
from app.models.user_preference import UserPreference
from app.repositories import users as user_repository
from app.schemas.domain import (
    PreferenceOut,
    PreferenceUpdate,
    ProfileOut,
    ProfileUpdate,
)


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


async def get_preferences(
    session: AsyncSession, user: User
) -> PreferenceOut:
    preference = await user_repository.preference_for_user(session, user.id)
    if preference is None:
        return PreferenceOut(expiry_reminder_enabled=False, expiry_reminder_hour=None)
    return PreferenceOut(
        expiry_reminder_enabled=preference.expiry_reminder_enabled,
        expiry_reminder_hour=preference.expiry_reminder_hour,
    )


async def update_preferences(
    session: AsyncSession, user: User, data: PreferenceUpdate
) -> PreferenceOut:
    preference = await user_repository.preference_for_user(session, user.id)
    if preference is None:
        preference = UserPreference(user_id=user.id, expiry_reminder_enabled=False)
        session.add(preference)
    if data.expiry_reminder_enabled is not None:
        preference.expiry_reminder_enabled = data.expiry_reminder_enabled
    if "expiry_reminder_hour" in data.model_fields_set:
        preference.expiry_reminder_hour = data.expiry_reminder_hour
    await session.commit()
    await session.refresh(preference)
    return PreferenceOut(
        expiry_reminder_enabled=preference.expiry_reminder_enabled,
        expiry_reminder_hour=preference.expiry_reminder_hour,
    )
