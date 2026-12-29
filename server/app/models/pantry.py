import uuid
from decimal import Decimal

from sqlalchemy import (
    CheckConstraint,
    ForeignKey,
    ForeignKeyConstraint,
    Index,
    Numeric,
    String,
    UniqueConstraint,
    Uuid,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.db import Base
from app.core.ids import uuid7
from app.models.base import TimestampMixin
from app.models.ingredient import Ingredient
from app.models.user import User


class PantryItem(Base, TimestampMixin):
    __tablename__ = "pantry_items"
    __table_args__ = (
        CheckConstraint(
            "ingredient_owner_id IS NULL OR ingredient_owner_id = user_id",
            name="pantry_ingredient_owner_matches_user",
        ),
        UniqueConstraint(
            "user_id", "ingredient_id", name="uq_pantry_items_user_ingredient"
        ),
        ForeignKeyConstraint(
            ["ingredient_id", "ingredient_owner_id"],
            ["ingredients.id", "ingredients.owner_id"],
            name="fk_pantry_items_ingredient_owner",
            ondelete="CASCADE",
        ),
        Index(
            "uq_pantry_items_user_client_request_id",
            "user_id",
            "client_request_id",
            unique=True,
            postgresql_where=text("client_request_id IS NOT NULL"),
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey(User.id, ondelete="CASCADE"))
    ingredient_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(Ingredient.id, ondelete="CASCADE")
    )
    ingredient_owner_id: Mapped[uuid.UUID | None] = mapped_column(Uuid)
    quantity_original: Mapped[Decimal] = mapped_column(Numeric(10, 3))
    unit_original: Mapped[str] = mapped_column(String(16))
    quantity_base: Mapped[Decimal] = mapped_column(Numeric(10, 3))
    client_request_id: Mapped[str | None] = mapped_column(String(64))
