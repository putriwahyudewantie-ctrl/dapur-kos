from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "9c1e4b8a7d2f"
down_revision: Union[str, None] = "7b892cd315fe"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, None] = None


def upgrade() -> None:
    op.drop_column("pantry_items", "purchased_at", schema="public")
    op.drop_column("pantry_items", "exact_expiry", schema="public")
    op.drop_column("cooked_log_items", "purchased_at", schema="public")
    op.drop_column("cooked_log_items", "exact_expiry", schema="public")
    op.drop_column("ingredients", "shelf_life_days", schema="public")
    op.drop_table("user_preferences", schema="public")


def downgrade() -> None:
    op.add_column(
        "ingredients",
        sa.Column("shelf_life_days", sa.Integer(), nullable=True),
        schema="public",
    )
    op.add_column(
        "cooked_log_items",
        sa.Column("exact_expiry", sa.DateTime(timezone=True), nullable=True),
        schema="public",
    )
    op.add_column(
        "cooked_log_items",
        sa.Column("purchased_at", sa.DateTime(timezone=True), nullable=True),
        schema="public",
    )
    op.add_column(
        "pantry_items",
        sa.Column("exact_expiry", sa.DateTime(timezone=True), nullable=True),
        schema="public",
    )
    op.add_column(
        "pantry_items",
        sa.Column("purchased_at", sa.DateTime(timezone=True), nullable=True),
        schema="public",
    )
    op.create_table(
        "user_preferences",
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.Column("user_id", sa.Uuid(), nullable=False),
        sa.Column("expiry_reminder_enabled", sa.Boolean(), nullable=False),
        sa.Column("expiry_reminder_hour", sa.Integer(), nullable=True),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.ForeignKeyConstraint(
            ["user_id"],
            ["auth.users.id"],
            name=op.f("fk_user_preferences_user_id_users"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_user_preferences")),
        sa.UniqueConstraint("user_id", name=op.f("uq_user_preferences_user_id")),
        schema="public",
    )
