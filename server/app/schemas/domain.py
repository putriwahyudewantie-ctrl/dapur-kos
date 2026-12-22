from datetime import date, datetime
from decimal import Decimal
from uuid import UUID

from pydantic import BaseModel, Field, field_validator, model_validator


class IngredientOut(BaseModel):
    id: UUID
    name: str
    base_unit: str
    shelf_life_days: int | None
    personal: bool


class PantryCreate(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    quantity: Decimal = Field(gt=0, max_digits=10, decimal_places=3)
    unit: str = Field(min_length=1, max_length=16)
    purchased_at: date | None = None
    exact_expiry: date | None = None
    personal: bool = False


class PantryUpdate(BaseModel):
    quantity: Decimal | None = Field(default=None, ge=0, max_digits=10, decimal_places=3)
    unit: str | None = Field(default=None, min_length=1, max_length=16)
    purchased_at: date | None = None
    exact_expiry: date | None = None

    @model_validator(mode="after")
    def require_update(self):
        if not self.model_fields_set:
            raise ValueError("Minimal satu field harus diubah")
        return self


class PantryOut(BaseModel):
    id: UUID
    ingredient_id: UUID
    name: str
    quantity: Decimal
    unit: str
    quantity_base: Decimal
    base_unit: str
    purchased_at: datetime | None
    exact_expiry: datetime | None
    estimated_expiry: datetime | None
    expiry_is_estimate: bool
    shelf_life_days: int | None
    personal: bool
    status: str


class RecipeIngredientOut(BaseModel):
    ingredient_id: UUID
    name: str
    quantity: Decimal
    unit: str
    available_quantity: Decimal
    available_unit: str
    available: bool


class RecipeStepOut(BaseModel):
    position: int
    instruction: str


class RecipeImageOut(BaseModel):
    url: str
    alt_text: str | None
    position: int
    is_primary: bool


class RecipeCardOut(BaseModel):
    id: UUID
    title: str
    servings: int
    source_reference: str | None
    favorite_count: int
    is_favorite: bool
    score: float
    available_ingredients: int
    total_ingredients: int
    missing_ingredients: list[str]
    ingredients: list[RecipeIngredientOut]
    steps: list[RecipeStepOut]
    images: list[RecipeImageOut]


class MealPlanEntryInput(BaseModel):
    entry_date: date
    recipe_id: UUID
    servings: int = Field(gt=0, le=20)


class MealPlanPreviewRequest(BaseModel):
    start_date: date
    horizon_days: int = Field(gt=0, le=31)
    entries: list[MealPlanEntryInput] = Field(max_length=100)

    @model_validator(mode="after")
    def unique_recipe_per_day(self):
        keys = [(entry.entry_date, entry.recipe_id) for entry in self.entries]
        if len(keys) != len(set(keys)):
            raise ValueError("Resep yang sama tidak boleh diulang pada hari yang sama")
        return self


class MealPlanSaveRequest(MealPlanPreviewRequest):
    horizon_days: int = Field(ge=3, le=7)
    name: str | None = Field(default=None, max_length=120)

    @model_validator(mode="after")
    def validate_horizon(self):
        if self.horizon_days not in {3, 5, 7}:
            raise ValueError("Horizon rencana harus 3, 5, atau 7 hari")
        return self


class ShortageOut(BaseModel):
    ingredient_id: UUID
    name: str
    needed: Decimal
    available: Decimal
    shortage: Decimal
    unit: str


class MealPlanEntryOut(MealPlanEntryInput):
    id: UUID


class PlanDayOut(BaseModel):
    entry_date: date
    recipe_ids: list[UUID]
    needs_restock: bool
    shortages: list[ShortageOut]


class MealPlanOut(BaseModel):
    id: UUID
    name: str | None
    start_date: date
    horizon_days: int
    entries: list[MealPlanEntryOut]
    simulation: list[PlanDayOut]


class CookedLogCreate(BaseModel):
    recipe_id: UUID
    meal_plan_entry_id: UUID | None = None
    servings: int = Field(gt=0, le=20)


class CookedLogItemOut(BaseModel):
    ingredient_id: UUID | None
    name: str
    amount: Decimal
    unit: str
    amount_base: Decimal
    base_unit: str


class CookedLogOut(BaseModel):
    id: UUID
    recipe_id: UUID | None
    meal_plan_entry_id: UUID | None
    servings: int
    cooked_at: datetime
    undone_at: datetime | None
    items: list[CookedLogItemOut]


class ProfileOut(BaseModel):
    id: UUID
    name: str | None
    email: str
    email_verified: bool


class ProfileUpdate(BaseModel):
    name: str | None = Field(default=None, max_length=120)
    email: str | None = Field(default=None, min_length=3, max_length=320)

    @field_validator("email")
    @classmethod
    def validate_email(cls, value: str | None) -> str | None:
        if value is None:
            return value
        cleaned = value.strip()
        local, separator, domain = cleaned.partition("@")
        if not separator or not local or "." not in domain or domain.startswith("."):
            raise ValueError("Email tidak valid")
        return cleaned

    @model_validator(mode="after")
    def require_update(self):
        if not self.model_fields_set:
            raise ValueError("Minimal satu field harus diubah")
        return self


class PreferenceOut(BaseModel):
    expiry_reminder_enabled: bool
    expiry_reminder_hour: int | None


class PreferenceUpdate(BaseModel):
    expiry_reminder_enabled: bool | None = None
    expiry_reminder_hour: int | None = Field(default=None, ge=0, le=23)

    @model_validator(mode="after")
    def require_update(self):
        if not self.model_fields_set:
            raise ValueError("Minimal satu field harus diubah")
        return self
