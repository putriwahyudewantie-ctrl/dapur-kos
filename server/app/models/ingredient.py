import uuid
from decimal import Decimal

from sqlalchemy import (
    Boolean,
    ForeignKey,
    Index,
    Integer,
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
from app.models.user import User


class Ingredient(Base, TimestampMixin):
    __tablename__ = "ingredients"
    __table_args__ = (
        UniqueConstraint("owner_id", "name", name="uq_ingredients_owner_name"),
        UniqueConstraint("id", "owner_id", name="uq_ingredients_id_owner"),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    owner_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey(User.id, ondelete="CASCADE")
    )
    name: Mapped[str] = mapped_column(String(120))
    base_unit: Mapped[str] = mapped_column(String(16))
    shelf_life_days: Mapped[int | None] = mapped_column(Integer)


class IngredientAlias(Base, TimestampMixin):
    __tablename__ = "ingredient_aliases"
    __table_args__ = (
        UniqueConstraint(
            "ingredient_id", "alias", name="uq_ingredient_aliases_ingredient_alias"
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    ingredient_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(Ingredient.id, ondelete="CASCADE")
    )
    alias: Mapped[str] = mapped_column(String(120))


class IngredientConversion(Base, TimestampMixin):
    __tablename__ = "ingredient_conversions"
    __table_args__ = (
        UniqueConstraint(
            "ingredient_id",
            "from_unit",
            "to_unit",
            name="uq_ingredient_conversions_ingredient_units",
        ),
        Index(
            "uq_ingredient_conversions_global_units",
            "from_unit",
            "to_unit",
            unique=True,
            postgresql_where=text("ingredient_id IS NULL"),
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    ingredient_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey(Ingredient.id, ondelete="CASCADE")
    )
    from_unit: Mapped[str] = mapped_column(String(16))
    to_unit: Mapped[str] = mapped_column(String(16))
    factor: Mapped[Decimal] = mapped_column(Numeric(12, 6))


class IngredientImage(Base, TimestampMixin):
    __tablename__ = "ingredient_images"
    __table_args__ = (
        UniqueConstraint(
            "ingredient_id", "position", name="uq_ingredient_images_ingredient_position"
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    ingredient_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(Ingredient.id, ondelete="CASCADE")
    )
    url: Mapped[str] = mapped_column(String(2048))
    source: Mapped[str] = mapped_column(String(16))
    provider: Mapped[str | None] = mapped_column(String(32))
    storage_key: Mapped[str | None] = mapped_column(String(255))
    content_type: Mapped[str | None] = mapped_column(String(64))
    size_bytes: Mapped[int | None] = mapped_column(Integer)
    width: Mapped[int | None] = mapped_column(Integer)
    height: Mapped[int | None] = mapped_column(Integer)
    alt_text: Mapped[str | None] = mapped_column(String(255))
    position: Mapped[int] = mapped_column(Integer, default=0)
    is_primary: Mapped[bool] = mapped_column(Boolean, default=False)
    uploaded_by: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey(User.id, ondelete="SET NULL")
    )
