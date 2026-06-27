from __future__ import annotations

from decimal import ROUND_HALF_UP, Decimal

from pydantic import BaseModel, field_serializer

from app.schemas.expense import ExpenseOut

_CENTS = Decimal("0.01")


def _money(v: Decimal | None) -> str | None:
    if v is None:
        return None
    return str(Decimal(v).quantize(_CENTS, rounding=ROUND_HALF_UP))


class CategorySlice(BaseModel):
    """One arc of the dashboard donut."""
    category_id: int
    label: str
    icon: str
    color: str
    value: Decimal

    @field_serializer("value")
    def _v(self, v: Decimal) -> str:
        return _money(v)


class BudgetStatus(BaseModel):
    threshold: Decimal | None
    spent: Decimal
    remaining: Decimal | None
    percent_used: int          # whole number, e.g. 96
    state: str                 # "healthy" | "caution" | "over" | "no_budget"

    @field_serializer("threshold", "spent", "remaining")
    def _m(self, v: Decimal | None) -> str | None:
        return _money(v)


class DashboardOut(BaseModel):
    month_label: str           # e.g. "June"
    total: Decimal
    budget: BudgetStatus
    by_category: list[CategorySlice]
    recent: list[ExpenseOut]

    @field_serializer("total")
    def _t(self, v: Decimal) -> str:
        return _money(v)


class MonthlyPoint(BaseModel):
    month: str                 # "Jan" .. "Dec"
    year: int
    total: Decimal

    @field_serializer("total")
    def _t(self, v: Decimal) -> str:
        return _money(v)


class MonthlyTrendOut(BaseModel):
    points: list[MonthlyPoint]
    change_pct: int | None     # vs previous month, signed whole number
