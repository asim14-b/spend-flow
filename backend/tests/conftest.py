"""Test fixtures: isolated in-memory SQLite, dependency overrides, async client.

The console email sender logs PINs; we capture them via a monkeypatched
`send_pin_email` so tests can complete the signup→login flow.
"""
from __future__ import annotations

import asyncio
from collections.abc import AsyncGenerator

import pytest
import pytest_asyncio
from httpx import ASGITransport, AsyncClient
from sqlalchemy.ext.asyncio import async_sessionmaker, create_async_engine

import app.services.email as email_service
from app.db.base import Base, import_all_models
from app.db.seed import seed_default_categories
from app.db.session import get_db
from app.main import create_app

import_all_models()


@pytest.fixture(scope="session")
def event_loop():
    loop = asyncio.new_event_loop()
    yield loop
    loop.close()


@pytest_asyncio.fixture
async def db_sessionmaker():
    # Shared in-memory DB across connections via StaticPool.
    from sqlalchemy.pool import StaticPool

    engine = create_async_engine(
        "sqlite+aiosqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    maker = async_sessionmaker(engine, expire_on_commit=False)
    async with maker() as db:
        await seed_default_categories(db)
        await db.commit()
    yield maker
    await engine.dispose()


@pytest_asyncio.fixture
async def client(db_sessionmaker) -> AsyncGenerator[AsyncClient, None]:
    app = create_app()

    async def _override_get_db():
        async with db_sessionmaker() as session:
            try:
                yield session
                await session.commit()
            except Exception:
                await session.rollback()
                raise

    app.dependency_overrides[get_db] = _override_get_db
    # Don't run create_app's lifespan (it would build its own engine); we've
    # already created + seeded the test DB above.
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


@pytest.fixture
def captured_pins(monkeypatch) -> list[dict]:
    """Capture PINs that would have been emailed."""
    sent: list[dict] = []

    async def _fake_send(*, to_email: str, full_name: str, pin: str) -> None:
        sent.append({"email": to_email, "name": full_name, "pin": pin})

    monkeypatch.setattr(email_service, "send_pin_email", _fake_send)
    # auth.py imported the symbol directly, so patch there too.
    import app.api.v1.auth as auth_mod
    monkeypatch.setattr(auth_mod, "send_pin_email", _fake_send)
    return sent


@pytest_asyncio.fixture
async def auth_client(client, captured_pins):
    """A client already signed up + logged in. Returns (client, headers, pin)."""
    await client.post(
        "/api/v1/auth/signup",
        json={"full_name": "Asim Raza", "email": "asim@spendflow.app", "mobile": None},
    )
    pin = captured_pins[-1]["pin"]
    resp = await client.post(
        "/api/v1/auth/login", json={"email": "asim@spendflow.app", "pin": pin}
    )
    token = resp.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}
    return client, headers, pin
