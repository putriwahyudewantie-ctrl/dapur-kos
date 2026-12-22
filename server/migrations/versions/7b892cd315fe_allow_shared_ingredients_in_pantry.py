from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "7b892cd315fe"
down_revision: Union[str, None] = "6ab51fd093c2"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, None] = None


def upgrade() -> None:
    op.drop_constraint(
        "fk_pantry_items_ingredient_owner",
        "pantry_items",
        schema="public",
        type_="foreignkey",
    )
    op.add_column(
        "pantry_items", sa.Column("ingredient_owner_id", sa.Uuid(), nullable=True), schema="public"
    )
    op.execute(
        """
        UPDATE public.pantry_items AS pantry
        SET ingredient_owner_id = ingredient.owner_id
        FROM public.ingredients AS ingredient
        WHERE ingredient.id = pantry.ingredient_id
            AND ingredient.owner_id IS NOT NULL
        """
    )
    op.create_check_constraint(
        op.f("ck_pantry_items_pantry_ingredient_owner_matches_user"),
        "pantry_items",
        "ingredient_owner_id IS NULL OR ingredient_owner_id = user_id",
        schema="public",
    )
    op.create_foreign_key(
        "fk_pantry_items_ingredient_owner",
        "pantry_items",
        "ingredients",
        ["ingredient_id", "ingredient_owner_id"],
        ["id", "owner_id"],
        source_schema="public",
        referent_schema="public",
        ondelete="CASCADE",
    )


def downgrade() -> None:
    op.drop_constraint(
        "fk_pantry_items_ingredient_owner",
        "pantry_items",
        schema="public",
        type_="foreignkey",
    )
    op.drop_constraint(
        op.f("ck_pantry_items_pantry_ingredient_owner_matches_user"),
        "pantry_items",
        schema="public",
        type_="check",
    )
    op.drop_column("pantry_items", "ingredient_owner_id", schema="public")
    op.create_foreign_key(
        "fk_pantry_items_ingredient_owner",
        "pantry_items",
        "ingredients",
        ["ingredient_id", "user_id"],
        ["id", "owner_id"],
        source_schema="public",
        referent_schema="public",
        ondelete="CASCADE",
    )
