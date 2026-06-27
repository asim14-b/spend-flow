"""Dashboard endpoint — month total, donut breakdown, budget status, recent."""
from __future__ import annotations

from fastapi import APIRouter

from app.core.deps import CurrentUser, DbSession
from app.schemas.dashboard import DashboardOut
from app.services.stats import build_dashboard

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


@router.get("", response_model=DashboardOut)
async def get_dashboard(user: CurrentUser, db: DbSession) -> DashboardOut:
    return await build_dashboard(db, user)
