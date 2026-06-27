"""Category endpoints — global defaults plus the user's own custom categories."""
from __future__ import annotations

from fastapi import APIRouter, HTTPException, status
from sqlalchemy import or_, select

from app.core.deps import CurrentUser, DbSession
from app.models import Category
from app.schemas.category import CategoryCreate, CategoryOut

router = APIRouter(prefix="/categories", tags=["categories"])


@router.get("", response_model=list[CategoryOut])
async def list_categories(user: CurrentUser, db: DbSession) -> list[Category]:
    rows = (
        await db.execute(
            select(Category)
            .where(or_(Category.user_id.is_(None), Category.user_id == user.id))
            .order_by(Category.is_default.desc(), Category.name.asc())
        )
    ).scalars().all()
    return list(rows)


@router.post("", response_model=CategoryOut, status_code=status.HTTP_201_CREATED)
async def create_category(payload: CategoryCreate, user: CurrentUser, db: DbSession) -> Category:
    name = payload.name.strip()
    clash = (
        await db.execute(
            select(Category).where(
                Category.name.ilike(name),
                or_(Category.user_id.is_(None), Category.user_id == user.id),
            )
        )
    ).scalar_one_or_none()
    if clash is not None:
        raise HTTPException(status.HTTP_409_CONFLICT, "A category with that name already exists.")

    category = Category(
        name=name, icon=payload.icon, color=payload.color,
        is_default=False, user_id=user.id,
    )
    db.add(category)
    await db.flush()
    return category
