from pydantic import BaseModel, Field


class IngredientCreate(BaseModel):
    name: str = Field(min_length=1, max_length=100)


class IngredientResponse(BaseModel):
    ingredient_id: int
    name: str


class IngredientInput(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    quantity: str = Field(min_length=1, max_length=100)
