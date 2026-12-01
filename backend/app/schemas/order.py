from pydantic import BaseModel, Field
from typing import Literal


class OrderCreate(BaseModel):
    dish_id: int = Field(gt=0)


class OrderStatusUpdate(BaseModel):
    status: Literal["accepted", "rejected"]
