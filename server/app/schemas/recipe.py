from uuid import UUID

from pydantic import BaseModel


class RecipeOut(BaseModel):
    id: UUID
    title: str
    servings: int
    source_reference: str | None
    favorite_count: int
    is_favorite: bool
