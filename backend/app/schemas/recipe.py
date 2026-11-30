from pydantic import BaseModel, Field, field_validator
from typing import Optional, Literal, Union
from decimal import Decimal
from app.schemas.ingredient import IngredientInput


class RecipeCreate(BaseModel):
    recipename: str
    category: Literal["breakfast", "lunch", "dinner", "dessert"]
    duration: int = Field(gt=0)
    budget: Decimal = Field(ge=0)
    photo: Optional[str] = None
    steps: str
    user_id: Optional[int] = None
    # ingredients: list[IngredientInput] = Field(default_factory=list)
    ingredients: list[IngredientInput]

    @field_validator("ingredients", mode="before")
    @classmethod
    def parse_ingredients(cls, value):

        # Case 1: Ingredients are provided as a text string.
        if isinstance(value, str):
            from app.utils.ingredient_parser import parse_ingredient_text

            return parse_ingredient_text(value)

        # Case 2: Ingredients are already a list.
        if isinstance(value, list):
            return value

        raise ValueError("Ingredients must be a text string or a list of ingredients")


class RecipeSearchRequest(BaseModel):
    ingredients: list[str] = Field(min_length=1)

    max_budget: Optional[Decimal] = Field(default=None, ge=0)
    max_duration: Optional[int] = Field(default=None, gt=0)

    category: Optional[Literal["breakfast", "lunch", "dinner", "dessert"]] = None

    @field_validator("ingredients")
    @classmethod
    def clean_ingredients(cls, ingredients):
        cleaned = [
            ingredient.strip()
            for ingredient in ingredients
            if ingredient and ingredient.strip()
        ]

        if not cleaned:
            raise ValueError("At least one valid ingredient is required")

        return cleaned
