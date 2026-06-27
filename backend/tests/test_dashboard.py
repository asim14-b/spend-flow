from __future__ import annotations

import pytest

pytestmark = pytest.mark.asyncio


async def _cat_id(client, headers, name="Food") -> int:
    cats = (await client.get("/api/v1/categories", headers=headers)).json()
    return next(c["id"] for c in cats if c["name"] == name)


async def test_dashboard_totals_and_budget_state(auth_client):
    client, headers, _ = auth_client
    # Set a low threshold so we can drive the caution/over states.
    await client.patch("/api/v1/me", json={"monthly_threshold": "1000"}, headers=headers)

    food = await _cat_id(client, headers, "Food")
    travel = await _cat_id(client, headers, "Travel")
    await client.post(
        "/api/v1/expenses",
        json={"name": "Lunch", "amount": "600", "category_id": food},
        headers=headers,
    )
    await client.post(
        "/api/v1/expenses",
        json={"name": "Careem", "amount": "500", "category_id": travel},
        headers=headers,
    )

    r = await client.get("/api/v1/dashboard", headers=headers)
    assert r.status_code == 200
    dash = r.json()
    assert dash["total"] == "1100.00"
    assert dash["budget"]["state"] == "over"  # 110% of 1000
    assert dash["budget"]["percent_used"] == 110
    # Donut slices present, sorted by value desc.
    labels = [s["label"] for s in dash["by_category"]]
    assert labels[0] == "Food"
    # Recent list reflects today's adds.
    assert len(dash["recent"]) == 2


async def test_dashboard_no_budget(auth_client):
    client, headers, _ = auth_client
    r = await client.get("/api/v1/dashboard", headers=headers)
    assert r.json()["budget"]["state"] == "no_budget"


async def test_monthly_trend_shape(auth_client):
    client, headers, _ = auth_client
    r = await client.get("/api/v1/history/monthly", params={"months": 6}, headers=headers)
    assert r.status_code == 200
    body = r.json()
    assert len(body["points"]) == 6
    assert {"month", "year", "total"} <= set(body["points"][0].keys())
