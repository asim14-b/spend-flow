"""History — filtered expense listing and the monthly trend series."""
from __future__ import annotations

from datetime import datetime

from fastapi import APIRouter, Query
from sqlalchemy import select
from sqlalchemy.orm import selectinload

from app.core.deps import CurrentUser, DbSession
from app.models import Expense
from app.schemas.dashboard import MonthlyTrendOut
from app.schemas.expense import ExpenseOut
from app.services.stats import monthly_trend

router = APIRouter(tags=["history"])


@router.get("/expenses", response_model=list[ExpenseOut])
async def list_expenses(
    user: CurrentUser,
    db: DbSession,
    q: str | None = Query(default=None, description="Name search (case-insensitive)"),
    category_id: int | None = Query(default=None),
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
) -> list[Expense]:
    stmt = (
        select(Expense)
        .options(selectinload(Expense.category))
        .where(Expense.user_id == user.id)
        .order_by(Expense.spent_at.desc())
    )
    if q:
        stmt = stmt.where(Expense.name.ilike(f"%{q.strip()}%"))
    if category_id is not None:
        stmt = stmt.where(Expense.category_id == category_id)
    if date_from is not None:
        stmt = stmt.where(Expense.spent_at >= date_from)
    if date_to is not None:
        stmt = stmt.where(Expense.spent_at <= date_to)

    rows = (await db.execute(stmt.limit(limit).offset(offset))).scalars().all()
    return list(rows)


@router.get("/history/monthly", response_model=MonthlyTrendOut)
async def history_monthly(
    user: CurrentUser,
    db: DbSession,
    months: int = Query(default=6, ge=1, le=24),
) -> MonthlyTrendOut:
    return await monthly_trend(db, user, months=months)
