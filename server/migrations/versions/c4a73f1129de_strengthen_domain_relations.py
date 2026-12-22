from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "c4a73f1129de"
down_revision: Union[str, None] = "e534b03bb3fa"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_unique_constraint(
        "uq_ingredients_id_owner", "ingredients", ["id", "owner_id"], schema="public"
    )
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
    op.create_index(
        "uq_ingredient_conversions_global_units",
        "ingredient_conversions",
        ["from_unit", "to_unit"],
        unique=True,
        schema="public",
        postgresql_where=sa.text("ingredient_id IS NULL"),
    )
    op.create_index(
        "uq_cooked_log_reversal_of_id",
        "cooked_log",
        ["reversal_of_id"],
        unique=True,
        schema="public",
        postgresql_where=sa.text("reversal_of_id IS NOT NULL"),
    )
    op.execute(
        """
        CREATE FUNCTION public.check_recipe_ingredient_is_shared()
        RETURNS trigger
        LANGUAGE plpgsql
        AS $$
        BEGIN
            IF EXISTS (
                SELECT 1
                FROM public.ingredients
                WHERE id = NEW.ingredient_id AND owner_id IS NOT NULL
            ) THEN
                RAISE EXCEPTION 'recipe ingredients must reference shared ingredients'
                    USING ERRCODE = '23514';
            END IF;
            RETURN NEW;
        END;
        $$
        """
    )
    op.execute(
        """
        CREATE TRIGGER trg_recipe_ingredients_shared_only
        BEFORE INSERT OR UPDATE OF ingredient_id ON public.recipe_ingredients
        FOR EACH ROW EXECUTE FUNCTION public.check_recipe_ingredient_is_shared()
        """
    )
    op.execute(
        """
        CREATE FUNCTION public.check_ingredient_stays_shared()
        RETURNS trigger
        LANGUAGE plpgsql
        AS $$
        BEGIN
            IF NEW.owner_id IS NOT NULL AND EXISTS (
                SELECT 1
                FROM public.recipe_ingredients
                WHERE ingredient_id = NEW.id
            ) THEN
                RAISE EXCEPTION 'ingredients used by shared recipes cannot become private'
                    USING ERRCODE = '23514';
            END IF;
            RETURN NEW;
        END;
        $$
        """
    )
    op.execute(
        """
        CREATE TRIGGER trg_ingredients_stay_shared
        BEFORE UPDATE OF owner_id ON public.ingredients
        FOR EACH ROW EXECUTE FUNCTION public.check_ingredient_stays_shared()
        """
    )
    op.execute(
        """
        CREATE FUNCTION public.check_cooked_log_relations()
        RETURNS trigger
        LANGUAGE plpgsql
        AS $$
        DECLARE
            entry_user_id uuid;
            entry_recipe_id uuid;
            original_user_id uuid;
        BEGIN
            IF NEW.meal_plan_entry_id IS NOT NULL THEN
                SELECT mp.user_id, mpe.recipe_id
                INTO entry_user_id, entry_recipe_id
                FROM public.meal_plan_entries AS mpe
                JOIN public.meal_plans AS mp ON mp.id = mpe.meal_plan_id
                WHERE mpe.id = NEW.meal_plan_entry_id;
                IF entry_user_id IS DISTINCT FROM NEW.user_id
                    OR entry_recipe_id IS DISTINCT FROM NEW.recipe_id THEN
                    RAISE EXCEPTION 'cooked log must match its meal plan entry owner and recipe'
                        USING ERRCODE = '23514';
                END IF;
            END IF;
            IF NEW.reversal_of_id IS NOT NULL THEN
                SELECT user_id INTO original_user_id
                FROM public.cooked_log
                WHERE id = NEW.reversal_of_id;
                IF original_user_id IS DISTINCT FROM NEW.user_id
                    OR NEW.reversal_of_id = NEW.id THEN
                    RAISE EXCEPTION 'cooked log reversal must reference another log from the same user'
                        USING ERRCODE = '23514';
                END IF;
            END IF;
            RETURN NEW;
        END;
        $$
        """
    )
    op.execute(
        """
        CREATE TRIGGER trg_cooked_log_relations
        BEFORE INSERT OR UPDATE OF user_id, meal_plan_entry_id, recipe_id, reversal_of_id
        ON public.cooked_log
        FOR EACH ROW EXECUTE FUNCTION public.check_cooked_log_relations()
        """
    )


def downgrade() -> None:
    op.execute("DROP TRIGGER trg_cooked_log_relations ON public.cooked_log")
    op.execute("DROP FUNCTION public.check_cooked_log_relations()")
    op.execute("DROP TRIGGER trg_ingredients_stay_shared ON public.ingredients")
    op.execute("DROP FUNCTION public.check_ingredient_stays_shared()")
    op.execute(
        "DROP TRIGGER trg_recipe_ingredients_shared_only ON public.recipe_ingredients"
    )
    op.execute("DROP FUNCTION public.check_recipe_ingredient_is_shared()")
    op.drop_index(
        "uq_cooked_log_reversal_of_id", table_name="cooked_log", schema="public"
    )
    op.drop_index(
        "uq_ingredient_conversions_global_units",
        table_name="ingredient_conversions",
        schema="public",
    )
    op.drop_constraint(
        "fk_pantry_items_ingredient_owner",
        "pantry_items",
        schema="public",
        type_="foreignkey",
    )
    op.drop_constraint(
        "uq_ingredients_id_owner", "ingredients", schema="public", type_="unique"
    )
