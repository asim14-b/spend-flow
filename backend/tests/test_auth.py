from __future__ import annotations

import pytest

pytestmark = pytest.mark.asyncio


async def test_signup_emits_pin_and_login_succeeds(client, captured_pins):
    r = await client.post(
        "/api/v1/auth/signup",
        json={"full_name": "Asim Raza", "email": "asim@spendflow.app"},
    )
    assert r.status_code == 201
    assert len(captured_pins) == 1
    pin = captured_pins[0]["pin"]
    assert pin.isdigit() and len(pin) == 6

    r = await client.post(
        "/api/v1/auth/login", json={"email": "asim@spendflow.app", "pin": pin}
    )
    assert r.status_code == 200
    body = r.json()
    assert body["access_token"] and body["refresh_token"]


async def test_duplicate_signup_conflicts(client, captured_pins):
    payload = {"full_name": "A", "email": "dup@spendflow.app"}
    assert (await client.post("/api/v1/auth/signup", json=payload)).status_code == 201
    assert (await client.post("/api/v1/auth/signup", json=payload)).status_code == 409


async def test_wrong_pin_rejected(client, captured_pins):
    await client.post(
        "/api/v1/auth/signup", json={"full_name": "A", "email": "x@spendflow.app"}
    )
    r = await client.post(
        "/api/v1/auth/login", json={"email": "x@spendflow.app", "pin": "000000"}
    )
    # Could be a real mismatch; either way it's a 401 (1-in-a-million it matches).
    assert r.status_code == 401


async def test_lockout_after_max_failures(client, captured_pins):
    await client.post(
        "/api/v1/auth/signup", json={"full_name": "A", "email": "lock@spendflow.app"}
    )
    real_pin = captured_pins[-1]["pin"]
    wrong = "111111" if real_pin != "111111" else "222222"

    for _ in range(5):
        await client.post(
            "/api/v1/auth/login", json={"email": "lock@spendflow.app", "pin": wrong}
        )
    # Now locked — even the correct PIN is refused with 429.
    r = await client.post(
        "/api/v1/auth/login", json={"email": "lock@spendflow.app", "pin": real_pin}
    )
    assert r.status_code == 429


async def test_refresh_returns_new_access_token(client, captured_pins):
    await client.post(
        "/api/v1/auth/signup", json={"full_name": "A", "email": "ref@spendflow.app"}
    )
    pin = captured_pins[-1]["pin"]
    login = await client.post(
        "/api/v1/auth/login", json={"email": "ref@spendflow.app", "pin": pin}
    )
    refresh_token = login.json()["refresh_token"]
    r = await client.post("/api/v1/auth/refresh", json={"refresh_token": refresh_token})
    assert r.status_code == 200
    assert r.json()["access_token"]


async def test_change_pin(auth_client):
    client, headers, pin = auth_client
    r = await client.post(
        "/api/v1/auth/change-pin",
        json={"current_pin": pin, "new_pin": "424242"},
        headers=headers,
    )
    assert r.status_code == 200
    # Old PIN no longer works; new one does.
    bad = await client.post(
        "/api/v1/auth/login", json={"email": "asim@spendflow.app", "pin": pin}
    )
    assert bad.status_code == 401
    good = await client.post(
        "/api/v1/auth/login", json={"email": "asim@spendflow.app", "pin": "424242"}
    )
    assert good.status_code == 200


async def test_protected_route_requires_token(client):
    assert (await client.get("/api/v1/me")).status_code in (401, 403)
