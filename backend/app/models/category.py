from __future__ import annotations

from datetime import datetime

from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base


class Category(Base):
    __tablename__ = "categories"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(80), nullable=False)
    icon: Mapped[str] = mapped_column(String(64), nullable=False, default="category")
    # Stored as a design-system token name, e.g. "--cat-food".
    color: Mapped[str] = mapped_column(String(64), nullable=False, default="--cat-misc")
    is_default: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)

    # null user_id == global default category available to everyone.
    user_id: Mapped[int | None] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), nullable=True, index=True
    )

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )

    user: Mapped["User | None"] = relationship(back_populates="categories")  # noqa: F821
    expenses: Mapped[list["Expense"]] = relationship(back_populates="category")  # noqa: F821
