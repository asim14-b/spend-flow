"""Seed the global default categories (from Asim's sheet + agreed additions).

Colors are stored as design-system token names so the Flutter app and the
design system stay in lockstep.
"""
from __future__ import annotations

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models import Category

DEFAULT_CATEGORIES: list[dict[str, str]] = [
    {"name": "Food", "icon": "restaurant", "color": "--cat-food"},
    {"name": "Utility Bill", "icon": "bolt", "color": "--cat-utility"},
    {"name": "Shisha", "icon": "cloud", "color": "--cat-shisha"},
    {"name": "Entertainment", "icon": "confirmation_number", "color": "--cat-entertainment"},
    {"name": "Travel", "icon": "flight", "color": "--cat-travel"},
    {"name": "Groceries", "icon": "shopping_basket", "color": "--cat-groceries"},
    {"name": "Health", "icon": "favorite", "color": "--cat-health"},
    {"name": "Shopping", "icon": "shopping_bag", "color": "--cat-shopping"},
    {"name": "Subscriptions", "icon": "subscriptions", "color": "--cat-subscriptions"},
    {"name": "Miscellaneous", "icon": "category", "color": "--cat-misc"},
]


async def seed_default_categories(db: AsyncSession) -> int:
    """Insert any missing global defaults. Returns how many were created."""
    existing = set(
        (
            await db.execute(
                select(Category.name).where(
                    Category.user_id.is_(None), Category.is_default.is_(True)
                )
            )
        )
        .scalars()
        .all()
    )
    created = 0
    for c in DEFAULT_CATEGORIES:
        if c["name"] in existing:
            continue
        db.add(Category(is_default=True, user_id=None, **c))
        created += 1
    if created:
        await db.flush()
    return created
