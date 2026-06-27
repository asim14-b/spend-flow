from __future__ import annotations

import pytest

pytestmark = pytest.mark.asyncio


async def _food_category_id(client, headers) -> int:
    r = await client.get("/api/v1/categories", headers=headers)
    assert r.status_code == 200
    cats = r.json()
    return next(c["id"] for c in cats if c["name"] == "Food")


async def test_default_categories_seeded(auth_client):
    client, headers, _ = auth_client
    r = await client.get("/api/v1/categories", headers=headers)
    names = {c["name"] for c in r.json()}
    assert {"Food", "Travel", "Groceries", "Subscriptions"} <= names


async def test_create_and_fetch_expense(auth_client):
    client, headers, _ = auth_client
    cat_id = await _food_category_id(client, headers)
    r = await client.post(
        "/api/v1/expenses",
        json={"name": "Lunch at Kolachi", "amount": "1250.00", "category_id": cat_id},
        headers=headers,
    )
    assert r.status_code == 201
    created = r.json()
    assert created["category"]["name"] == "Food"
    assert created["amount"] == "1250.00"

    got = await client.get(f"/api/v1/expenses/{created['id']}", headers=headers)
    assert got.status_code == 200
    assert got.json()["name"] == "Lunch at Kolachi"


async def test_update_and_delete_expense(auth_client):
    client, headers, _ = auth_client
    cat_id = await _food_category_id(client, headers)
    created = (
        await client.post(
            "/api/v1/expenses",
            json={"name": "Coffee", "amount": "300", "category_id": cat_id},
            headers=headers,
        )
    ).json()

    patched = await client.patch(
        f"/api/v1/expenses/{created['id']}",
        json={"amount": "350"},
        headers=headers,
    )
    assert patched.status_code == 200
    assert patched.json()["amount"] == "350.00"

    deleted = await client.delete(f"/api/v1/expenses/{created['id']}", headers=headers)
    assert deleted.status_code == 204
    assert (
        await client.get(f"/api/v1/expenses/{created['id']}", headers=headers)
    ).status_code == 404


async def test_create_custom_category(auth_client):
    client, headers, _ = auth_client
    r = await client.post(
        "/api/v1/categories",
        json={"name": "Gym", "icon": "fitness_center", "color": "--cat-health"},
        headers=headers,
    )
    assert r.status_code == 201
    assert r.json()["name"] == "Gym"
    assert r.json()["is_default"] is False


async def test_history_search_filter(auth_client):
    client, headers, _ = auth_client
    cat_id = await _food_category_id(client, headers)
    for name in ("Kolachi dinner", "Careem ride", "Kolachi lunch"):
        await client.post(
            "/api/v1/expenses",
            json={"name": name, "amount": "500", "category_id": cat_id},
            headers=headers,
        )
    r = await client.get("/api/v1/expenses", params={"q": "kolachi"}, headers=headers)
    assert r.status_code == 200
    names = [e["name"] for e in r.json()]
    assert len(names) == 2
    assert all("Kolachi" in n for n in names)
