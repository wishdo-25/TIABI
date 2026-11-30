from pydantic import BaseModel, Field
from typing import Optional, Literal
from decimal import Decimal


class RecipeCreate(BaseModel):
    recipename: str
    category: Literal["breakfast", "lunch", "dinner", "dessert"]
    duration: int = Field(gt=0)
    budget: Decimal = Field(ge=0)
    photo: Optional[str] = None
    steps: str
    user_id: Optional[int] = None
