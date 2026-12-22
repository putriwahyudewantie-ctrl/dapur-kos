from decimal import Decimal
from uuid import UUID

from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import AppError
from app.models.ingredient import Ingredient
from app.repositories import ingredients as ingredient_repository

UNIT_ALIASES = {
    "g": "gram",
    "gr": "gram",
    "gram": "gram",
    "kg": "kilogram",
    "kilogram": "kilogram",
    "ml": "mililiter",
    "mililiter": "mililiter",
    "l": "liter",
    "liter": "liter",
}


def normalize_unit(unit: str) -> str:
    cleaned = " ".join(unit.strip().lower().split())
    return UNIT_ALIASES.get(cleaned, cleaned)


async def to_base_quantity(
    session: AsyncSession,
    ingredient: Ingredient,
    quantity: Decimal,
    unit: str,
) -> tuple[Decimal, str]:
    source_unit = normalize_unit(unit)
    base_unit = normalize_unit(ingredient.base_unit)
    if source_unit == base_unit:
        return quantity, ingredient.base_unit
    factor = await ingredient_repository.conversion_factor(
        session, ingredient.id, source_unit, base_unit
    )
    if factor is None:
        raise AppError(
            f"Satuan {unit} belum bisa dikonversi untuk {ingredient.name}",
            details={"ingredient_id": str(ingredient.id), "unit": unit},
        )
    return quantity * Decimal(factor), ingredient.base_unit


async def base_to_unit_factor(
    session: AsyncSession, ingredient_id: UUID, base_unit: str, unit: str
) -> Decimal | None:
    target_unit = normalize_unit(unit)
    normalized_base = normalize_unit(base_unit)
    if target_unit == normalized_base:
        return Decimal(1)
    direct = await ingredient_repository.conversion_factor(
        session, ingredient_id, target_unit, normalized_base
    )
    if direct is not None and Decimal(direct) != 0:
        return Decimal(direct)
    reverse = await ingredient_repository.conversion_factor(
        session, ingredient_id, normalized_base, target_unit
    )
    if reverse is not None and Decimal(reverse) != 0:
        return Decimal(1) / Decimal(reverse)
    return None
