import datetime
import uuid
from decimal import Decimal

from sqlalchemy import (
    Date,
    DateTime,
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
from app.models.recipe import Recipe
from app.models.user import User


class MealPlan(Base, TimestampMixin):
    __tablename__ = "meal_plans"
    __table_args__ = (
        Index(
            "uq_meal_plans_user_client_request_id",
            "user_id",
            "client_request_id",
            unique=True,
            postgresql_where=text("client_request_id IS NOT NULL"),
        ),
    )
    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey(User.id, ondelete="CASCADE"))
    name: Mapped[str | None] = mapped_column(String(120))
    start_date: Mapped[datetime.date] = mapped_column(Date)
    horizon_days: Mapped[int] = mapped_column(Integer)
    status: Mapped[str] = mapped_column(
        String(16), default="active", server_default="active"
    )
    client_request_id: Mapped[str | None] = mapped_column(String(64))


class MealPlanEntry(Base, TimestampMixin):
    __tablename__ = "meal_plan_entries"
    __table_args__ = (
        UniqueConstraint(
            "meal_plan_id",
            "entry_date",
            "recipe_id",
            name="uq_meal_plan_entries_plan_date_recipe",
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    meal_plan_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(MealPlan.id, ondelete="CASCADE")
    )
    entry_date: Mapped[datetime.date] = mapped_column(Date)
    recipe_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(Recipe.id, ondelete="CASCADE")
    )
    servings: Mapped[int] = mapped_column(Integer)


class CookedLog(Base, TimestampMixin):
    __tablename__ = "cooked_log"
    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey(User.id, ondelete="CASCADE"))
    meal_plan_entry_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey(MealPlanEntry.id, ondelete="SET NULL"), unique=True
    )
    recipe_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey(Recipe.id, ondelete="SET NULL")
    )
    servings: Mapped[int] = mapped_column(Integer)
    cooked_at: Mapped[datetime.datetime] = mapped_column(DateTime(timezone=True))
    undone_at: Mapped[datetime.datetime | None] = mapped_column(DateTime(timezone=True))
    reversal_of_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("cooked_log.id", ondelete="SET NULL")
    )
    client_request_id: Mapped[str | None] = mapped_column(String(64))

    __table_args__ = (
        Index(
            "uq_cooked_log_reversal_of_id",
            "reversal_of_id",
            unique=True,
            postgresql_where=text("reversal_of_id IS NOT NULL"),
        ),
        Index(
            "uq_cooked_log_user_client_request_id",
            "user_id",
            "client_request_id",
            unique=True,
            postgresql_where=text("client_request_id IS NOT NULL"),
        ),
    )


class CookedLogItem(Base):
    __tablename__ = "cooked_log_items"

    id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True, default=uuid7)
    cooked_log_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey(CookedLog.id, ondelete="CASCADE"), index=True
    )
    pantry_item_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("pantry_items.id", ondelete="SET NULL")
    )
    ingredient_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("ingredients.id", ondelete="SET NULL")
    )
    ingredient_name: Mapped[str] = mapped_column(String(120))
    base_unit: Mapped[str] = mapped_column(String(16))
    quantity_original: Mapped[Decimal] = mapped_column(Numeric(10, 3))
    unit_original: Mapped[str] = mapped_column(String(16))
    quantity_base: Mapped[Decimal] = mapped_column(Numeric(10, 3))
