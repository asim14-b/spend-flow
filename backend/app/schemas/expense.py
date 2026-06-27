from __future__ import annotations

from datetime import datetime
from decimal import ROUND_HALF_UP, Decimal

from pydantic import BaseModel, ConfigDict, Field, field_serializer, field_validator

from app.schemas.category import CategoryOut

_CENTS = Decimal("0.01")


def _quantize_money(v: Decimal | None) -> Decimal | None:
    if v is None:
        return None
    return Decimal(v).quantize(_CENTS, rounding=ROUND_HALF_UP)


class ExpenseCreate(BaseModel):
    name: str = Field(min_length=1, max_length=160)
    amount: Decimal = Field(gt=0)
    category_id: int
    spent_at: datetime | None = None
    note: str | None = Field(default=None, max_length=500)

    @field_validator("amount")
    @classmethod
    def _q(cls, v: Decimal) -> Decimal:
        return _quantize_money(v)


class ExpenseUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=160)
    amount: Decimal | None = Field(default=None, gt=0)
    category_id: int | None = None
    spent_at: datetime | None = None
    note: str | None = Field(default=None, max_length=500)

    @field_validator("amount")
    @classmethod
    def _q(cls, v: Decimal | None) -> Decimal | None:
        return _quantize_money(v)


class ExpenseOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    amount: Decimal
    spent_at: datetime
    note: str | None
    category: CategoryOut

    @field_serializer("amount")
    def _ser_amount(self, v: Decimal) -> str:
        # Guarantee 2dp output regardless of DB scale behavior (SQLite vs Postgres).
        return str(_quantize_money(v))
