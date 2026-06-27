"""Aggregation helpers for the dashboard + history endpoints."""
from __future__ import annotations

import calendar
from datetime import datetime, timezone
from decimal import Decimal

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.models import Category, Expense, User
from app.schemas.dashboard import (
    BudgetStatus,
    CategorySlice,
    DashboardOut,
    MonthlyPoint,
    MonthlyTrendOut,
)
from app.schemas.expense import ExpenseOut

_MONTH_ABBR = list(calendar.month_abbr)  # ["", "Jan", "Feb", ...]


def _month_bounds(dt: datetime) -> tuple[datetime, datetime]:
    start = dt.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
    last_day = calendar.monthrange(dt.year, dt.month)[1]
    end = dt.replace(day=last_day, hour=23, minute=59, second=59, microsecond=999999)
    return start, end


def budget_state(percent: int, has_budget: bool) -> str:
    if not has_budget:
        return "no_budget"
    if percent >= 100:
        return "over"
    if percent >= 95:
        return "caution"
    return "healthy"


def compute_budget(spent: Decimal, threshold: Decimal | None) -> BudgetStatus:
    if threshold is None or threshold <= 0:
        return BudgetStatus(
            threshold=threshold, spent=spent, remaining=None,
            percent_used=0, state="no_budget",
        )
    percent = int((spent / threshold) * 100)
    remaining = threshold - spent
    return BudgetStatus(
        threshold=threshold,
        spent=spent,
        remaining=remaining,
        percent_used=percent,
        state=budget_state(percent, has_budget=True),
    )


async def build_dashboard(db: AsyncSession, user: User, now: datetime | None = None) -> DashboardOut:
    now = now or datetime.now(timezone.utc)
    start, end = _month_bounds(now)

    # Per-category totals for the current month (drives the donut).
    cat_rows = (
        await db.execute(
            select(
                Category.id, Category.name, Category.icon, Category.color,
                func.coalesce(func.sum(Expense.amount), 0),
            )
            .join(Expense, Expense.category_id == Category.id)
            .where(
                Expense.user_id == user.id,
                Expense.spent_at >= start,
                Expense.spent_at <= end,
            )
            .group_by(Category.id)
            .order_by(func.sum(Expense.amount).desc())
        )
    ).all()

    by_category = [
        CategorySlice(category_id=cid, label=name, icon=icon, color=color, value=Decimal(total))
        for (cid, name, icon, color, total) in cat_rows
    ]
    total = sum((s.value for s in by_category), Decimal(0))

    budget = compute_budget(total, user.monthly_threshold)

    # Recent: today's expenses, falling back to the last 5 overall.
    today_start = now.replace(hour=0, minute=0, second=0, microsecond=0)
    recent_q = (
        select(Expense)
        .options(selectinload(Expense.category))
        .where(Expense.user_id == user.id, Expense.spent_at >= today_start)
        .order_by(Expense.spent_at.desc())
    )
    recent = list((await db.execute(recent_q)).scalars().all())
    if not recent:
        fallback_q = (
            select(Expense)
            .options(selectinload(Expense.category))
            .where(Expense.user_id == user.id)
            .order_by(Expense.spent_at.desc())
            .limit(5)
        )
        recent = list((await db.execute(fallback_q)).scalars().all())

    return DashboardOut(
        month_label=calendar.month_name[now.month],
        total=total,
        budget=budget,
        by_category=by_category,
        recent=[ExpenseOut.model_validate(e) for e in recent],
    )


async def monthly_trend(db: AsyncSession, user: User, months: int = 6,
                        now: datetime | None = None) -> MonthlyTrendOut:
    now = now or datetime.now(timezone.utc)

    # Build the window of (year, month) we want, oldest first.
    window: list[tuple[int, int]] = []
    y, m = now.year, now.month
    for _ in range(months):
        window.append((y, m))
        m -= 1
        if m == 0:
            m = 12
            y -= 1
    window.reverse()

    earliest = datetime(window[0][0], window[0][1], 1, tzinfo=timezone.utc)

    rows = (
        await db.execute(
            select(Expense.spent_at, Expense.amount).where(
                Expense.user_id == user.id, Expense.spent_at >= earliest
            )
        )
    ).all()

    totals: dict[tuple[int, int], Decimal] = {key: Decimal(0) for key in window}
    for spent_at, amount in rows:
        key = (spent_at.year, spent_at.month)
        if key in totals:
            totals[key] += amount

    points = [
        MonthlyPoint(month=_MONTH_ABBR[mo], year=yr, total=totals[(yr, mo)])
        for (yr, mo) in window
    ]

    change_pct: int | None = None
    if len(points) >= 2:
        prev, curr = points[-2].total, points[-1].total
        if prev > 0:
            change_pct = int(((curr - prev) / prev) * 100)

    return MonthlyTrendOut(points=points, change_pct=change_pct)
