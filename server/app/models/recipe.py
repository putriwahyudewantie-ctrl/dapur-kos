import uuid
from decimal import Decimal

from sqlalchemy import (
    Boolean,
    ForeignKey,
    Integer,
    Numeric,
    String,
    Text,
    UniqueConstraint,
    Uuid,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.db import Base
from app.core.ids import uuid7
from app.models.base import TimestampMixin
from app.models.ingredient import Ingredient
from app.models.user import User


class Recipe(Base, TimestampMixin):
    __tablename__ = "recipes"
    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    title: Mapped[str] = mapped_column(String(160))
    servings: Mapped[int] = mapped_column(Integer, default=1)
    source_reference: Mapped[str | None] = mapped_column(String(2048))


class RecipeIngredient(Base, TimestampMixin):
    __tablename__ = "recipe_ingredients"
    __table_args__ = (
        UniqueConstraint(
            "recipe_id", "ingredient_id", name="uq_recipe_ingredients_recipe_ingredient"
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    recipe_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(Recipe.id, ondelete="CASCADE")
    )
    ingredient_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(Ingredient.id, ondelete="CASCADE")
    )
    quantity: Mapped[Decimal] = mapped_column(Numeric(10, 3))
    unit: Mapped[str] = mapped_column(String(16))


class RecipeStep(Base, TimestampMixin):
    __tablename__ = "recipe_steps"
    __table_args__ = (
        UniqueConstraint(
            "recipe_id", "position", name="uq_recipe_steps_recipe_position"
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    recipe_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(Recipe.id, ondelete="CASCADE")
    )
    position: Mapped[int] = mapped_column(Integer)
    instruction: Mapped[str] = mapped_column(Text)


class RecipeCategory(Base, TimestampMixin):
    __tablename__ = "recipe_categories"
    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    name: Mapped[str] = mapped_column(String(60), unique=True)


class RecipeCategoryLink(Base, TimestampMixin):
    __tablename__ = "recipe_category_links"
    __table_args__ = (
        UniqueConstraint(
            "recipe_id", "category_id", name="uq_recipe_category_links_recipe_category"
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    recipe_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(Recipe.id, ondelete="CASCADE")
    )
    category_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(RecipeCategory.id, ondelete="CASCADE")
    )


class RecipeImage(Base, TimestampMixin):
    __tablename__ = "recipe_images"
    __table_args__ = (
        UniqueConstraint(
            "recipe_id", "position", name="uq_recipe_images_recipe_position"
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    recipe_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(Recipe.id, ondelete="CASCADE")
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
