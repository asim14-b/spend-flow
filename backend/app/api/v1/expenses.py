"""Expense CRUD, always scoped to the authenticated user."""
from __future__ import annotations

from fastapi import APIRouter, HTTPException, Response, status
from sqlalchemy import or_, select
from sqlalchemy.orm import selectinload

from app.core.deps import CurrentUser, DbSession
from app.models import Category, Expense
from app.schemas.expense import ExpenseCreate, ExpenseOut, ExpenseUpdate

router = APIRouter(prefix="/expenses", tags=["expenses"])


async def _resolve_category(db: DbSession, user_id: int, category_id: int) -> Category:
    category = (
        await db.execute(
            select(Category).where(
                Category.id == category_id,
                or_(Category.user_id.is_(None), Category.user_id == user_id),
            )
        )
    ).scalar_one_or_none()
    if category is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Category not found.")
    return category


async def _get_owned(db: DbSession, user_id: int, expense_id: int) -> Expense:
    expense = (
        await db.execute(
            select(Expense)
            .options(selectinload(Expense.category))
            .where(Expense.id == expense_id, Expense.user_id == user_id)
        )
    ).scalar_one_or_none()
    if expense is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Expense not found.")
    return expense


@router.post("", response_model=ExpenseOut, status_code=status.HTTP_201_CREATED)
async def create_expense(payload: ExpenseCreate, user: CurrentUser, db: DbSession) -> Expense:
    await _resolve_category(db, user.id, payload.category_id)
    expense = Expense(
        user_id=user.id,
        category_id=payload.category_id,
        name=payload.name.strip(),
        amount=payload.amount,
        note=payload.note,
    )
    if payload.spent_at is not None:
        expense.spent_at = payload.spent_at
    db.add(expense)
    await db.flush()
    return await _get_owned(db, user.id, expense.id)


@router.get("/{expense_id}", response_model=ExpenseOut)
async def get_expense(expense_id: int, user: CurrentUser, db: DbSession) -> Expense:
    return await _get_owned(db, user.id, expense_id)


@router.patch("/{expense_id}", response_model=ExpenseOut)
async def update_expense(
    expense_id: int, payload: ExpenseUpdate, user: CurrentUser, db: DbSession
) -> Expense:
    expense = await _get_owned(db, user.id, expense_id)
    data = payload.model_dump(exclude_unset=True)
    if "category_id" in data and data["category_id"] is not None:
        await _resolve_category(db, user.id, data["category_id"])
    for field, value in data.items():
        setattr(expense, field, value)
    await db.flush()
    return await _get_owned(db, user.id, expense.id)


@router.delete("/{expense_id}", status_code=status.HTTP_204_NO_CONTENT, response_class=Response)
async def delete_expense(expense_id: int, user: CurrentUser, db: DbSession) -> Response:
    expense = await _get_owned(db, user.id, expense_id)
    await db.delete(expense)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
