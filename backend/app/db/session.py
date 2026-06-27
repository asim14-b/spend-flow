"""Async SQLAlchemy engine and session factory (DB-agnostic: SQLite or Postgres)."""
from __future__ import annotations

from collections.abc import AsyncGenerator

from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine

from app.core.config import settings


def engine_kwargs(url: str) -> dict:
    """Driver-specific engine options for `url`, shared by the app and Alembic.

    - SQLite needs ``check_same_thread=False`` for the async driver.
    - asyncpg through a transaction pooler (Supabase / PgBouncer) must disable
      the prepared-statement cache, otherwise statements collide across pooled
      connections. ``statement_cache_size=0`` makes asyncpg use unnamed
      statements, which the pooler handles for both queries and migrations.
    """
    if url.startswith("sqlite"):
        return {"connect_args": {"check_same_thread": False}}
    if "+asyncpg" in url:
        connect_args: dict = {}
        # Supabase / PgBouncer transaction pooler: no cached prepared statements.
        if settings.db_disable_prepared_statements or "pooler.supabase.com" in url:
            connect_args["statement_cache_size"] = 0
        # Supabase requires TLS. asyncpg takes libpq-style ssl modes as strings;
        # "require" encrypts without enforcing CA verification (note: asyncpg does
        # NOT understand a "?sslmode=" query param — pass it here instead).
        if "supabase." in url or settings.db_require_ssl:
            connect_args["ssl"] = "require"
        if connect_args:
            return {"connect_args": connect_args}
    return {}


engine = create_async_engine(
    settings.database_url,
    echo=False,
    future=True,
    **engine_kwargs(settings.database_url),
)

AsyncSessionLocal = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)


async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """FastAPI dependency yielding a request-scoped async session."""
    async with AsyncSessionLocal() as session:
        try:
            yield session
            await session.commit()
        except Exception:
            await session.rollback()
            raise
