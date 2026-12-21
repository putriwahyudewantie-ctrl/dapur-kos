import uuid

from sqlalchemy import Boolean, ForeignKey, Integer, Uuid
from sqlalchemy.orm import Mapped, mapped_column

from app.core.db import Base
from app.core.ids import uuid7
from app.models.base import TimestampMixin
from app.models.user import User


class UserPreference(Base, TimestampMixin):
    __tablename__ = "user_preferences"
    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(User.id, ondelete="CASCADE"), unique=True
    )
    expiry_reminder_enabled: Mapped[bool] = mapped_column(Boolean, default=False)
    expiry_reminder_hour: Mapped[int | None] = mapped_column(Integer)
