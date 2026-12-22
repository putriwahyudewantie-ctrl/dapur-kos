from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "6ab51fd093c2"
down_revision: Union[str, None] = "c4a73f1129de"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column("meal_plans", sa.Column("name", sa.String(length=120), nullable=True), schema="public")
    op.create_table(
        "cooked_log_items",
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.Column("cooked_log_id", sa.Uuid(), nullable=False),
        sa.Column("pantry_item_id", sa.Uuid(), nullable=True),
        sa.Column("ingredient_id", sa.Uuid(), nullable=True),
        sa.Column("ingredient_name", sa.String(length=120), nullable=False),
        sa.Column("base_unit", sa.String(length=16), nullable=False),
        sa.Column("quantity_original", sa.Numeric(precision=10, scale=3), nullable=False),
        sa.Column("unit_original", sa.String(length=16), nullable=False),
        sa.Column("quantity_base", sa.Numeric(precision=10, scale=3), nullable=False),
        sa.Column("purchased_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("exact_expiry", sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(
            ["cooked_log_id"],
            ["public.cooked_log.id"],
            name=op.f("fk_cooked_log_items_cooked_log_id_cooked_log"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["ingredient_id"],
            ["public.ingredients.id"],
            name=op.f("fk_cooked_log_items_ingredient_id_ingredients"),
            ondelete="SET NULL",
        ),
        sa.ForeignKeyConstraint(
            ["pantry_item_id"],
            ["public.pantry_items.id"],
            name=op.f("fk_cooked_log_items_pantry_item_id_pantry_items"),
            ondelete="SET NULL",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_cooked_log_items")),
        schema="public",
    )
    op.create_index(
        op.f("ix_cooked_log_items_cooked_log_id"),
        "cooked_log_items",
        ["cooked_log_id"],
        schema="public",
    )


def downgrade() -> None:
    op.drop_index(
        op.f("ix_cooked_log_items_cooked_log_id"),
        table_name="cooked_log_items",
        schema="public",
    )
    op.drop_table("cooked_log_items", schema="public")
    op.drop_column("meal_plans", "name", schema="public")
