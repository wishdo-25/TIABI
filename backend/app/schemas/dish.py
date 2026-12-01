from pydantic import BaseModel, Field
from decimal import Decimal
from typing import Optional


class DishCreate(BaseModel):
    dishname: str = Field(min_length=2, max_length=100)
    duration: int = Field(gt=0)
    budget: Decimal = Field(ge=0)
    recipe_id: Optional[int] = Field(default=None, gt=0)


class DishSearchRequest(BaseModel):
    dishname: str = Field(min_length=1, max_length=100)
    max_duration: int = Field(gt=0)
    max_budget: Decimal = Field(ge=0)
