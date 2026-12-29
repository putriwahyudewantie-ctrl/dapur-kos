from datetime import date, timedelta
from uuid import uuid4

from app.seed import seed

PASSWORD = "rahasia123"


def auth_header(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


def request_header(request_id: str) -> dict[str, str]:
    return {"X-Client-Request-Id": request_id}


async def register(client, email: str) -> str:
    response = await client.post(
        "/auth/register",
        json={"email": email, "password": PASSWORD, "name": "Koki"},
    )
    assert response.status_code == 201
    return response.json()["token"]


async def seeded(client, db_session, email: str):
    await seed(db_session)
    return auth_header(await register(client, email))


async def pantry_quantity(client, headers, name: str) -> str:
    rows = (await client.get("/pantry", headers=headers)).json()
    return next(row for row in rows if row["name"] == name)["quantity"]


async def test_pantry_replay_applies_each_operation_once(client, db_session):
    headers = await seeded(client, db_session, "pantry-replay@example.com")
    add_id = str(uuid4())
    payload = {"name": "Kangkung", "quantity": "1", "unit": "iket"}

    first = await client.post(
        "/pantry", headers=headers | request_header(add_id), json=payload
    )
    replay = await client.post(
        "/pantry", headers=headers | request_header(add_id), json=payload
    )
    assert first.status_code == 201
    assert replay.status_code == 201
    assert first.json()["id"] == replay.json()["id"]
    assert await pantry_quantity(client, headers, "Kangkung") == "1.000"
    assert replay.json()["quantity_base"] == "100.000"

    item_id = first.json()["id"]
    patch_id = str(uuid4())
    patch_payload = {"quantity": "2", "unit": "iket"}
    patched = await client.patch(
        f"/pantry/{item_id}",
        headers=headers | request_header(patch_id),
        json=patch_payload,
    )
    patched_replay = await client.patch(
        f"/pantry/{item_id}",
        headers=headers | request_header(patch_id),
        json=patch_payload,
    )
    assert patched.status_code == 200
    assert patched_replay.json() == patched.json()
    assert await pantry_quantity(client, headers, "Kangkung") == "2.000"

    delete_id = str(uuid4())
    assert (
        await client.delete(
            f"/pantry/{item_id}", headers=headers | request_header(delete_id)
        )
    ).status_code == 204
    assert (
        await client.delete(
            f"/pantry/{item_id}", headers=headers | request_header(delete_id)
        )
    ).status_code == 204
    assert (await client.get("/pantry", headers=headers)).json() == []


async def test_cooked_log_and_undo_replay_deduct_once(client, db_session):
    headers = await seeded(client, db_session, "cooked-replay@example.com")
    quantities = {
        "Telur": ("4", "butir"),
        "Kangkung": ("2", "iket"),
        "Wortel": ("2", "buah"),
        "Bawang putih": ("4", "siung"),
        "Cabe": ("4", "buah"),
    }
    for name, (quantity, unit) in quantities.items():
        response = await client.post(
            "/pantry",
            headers=headers,
            json={"name": name, "quantity": quantity, "unit": unit},
        )
        assert response.status_code == 201
    recipes = (await client.get("/recipes", headers=headers)).json()
    recipe = next(row for row in recipes if row["title"] == "Telur Dadar Sayur")

    create_id = str(uuid4())
    payload = {"recipe_id": recipe["id"], "servings": 2}
    first = await client.post(
        "/cooked-logs", headers=headers | request_header(create_id), json=payload
    )
    replay = await client.post(
        "/cooked-logs", headers=headers | request_header(create_id), json=payload
    )
    assert first.status_code == 201
    assert first.json()["id"] == replay.json()["id"]
    assert await pantry_quantity(client, headers, "Telur") == "2.000"
    assert len((await client.get("/cooked-logs", headers=headers)).json()) == 1

    undo_id = str(uuid4())
    undone = await client.post(
        f"/cooked-logs/{first.json()['id']}/undo",
        headers=headers | request_header(undo_id),
    )
    undone_replay = await client.post(
        f"/cooked-logs/{first.json()['id']}/undo",
        headers=headers | request_header(undo_id),
    )
    assert undone.status_code == 200
    assert undone_replay.json()["id"] == undone.json()["id"]
    assert undone_replay.json()["undone_at"] is not None
    assert await pantry_quantity(client, headers, "Telur") == "4.000"

    different = await client.post(
        f"/cooked-logs/{first.json()['id']}/undo",
        headers=headers | request_header(str(uuid4())),
    )
    assert different.status_code == 409


async def test_meal_plan_replay_creates_updates_and_deletes_once(client, db_session):
    headers = await seeded(client, db_session, "plan-replay@example.com")
    recipes = (await client.get("/recipes", headers=headers)).json()
    recipe_id = recipes[0]["id"]
    start = date.today()
    payload = {
        "name": "Rencana satu",
        "start_date": start.isoformat(),
        "horizon_days": 3,
        "entries": [
            {"entry_date": start.isoformat(), "recipe_id": recipe_id, "servings": 2}
        ],
    }

    create_id = str(uuid4())
    first = await client.post(
        "/meal-plans", headers=headers | request_header(create_id), json=payload
    )
    replay = await client.post(
        "/meal-plans", headers=headers | request_header(create_id), json=payload
    )
    assert first.status_code == 201
    assert first.json()["id"] == replay.json()["id"]
    assert len((await client.get("/meal-plans", headers=headers)).json()) == 1

    plan_id = first.json()["id"]
    update_id = str(uuid4())
    updated_payload = payload | {"name": "Rencana dua"}
    updated = await client.put(
        f"/meal-plans/{plan_id}",
        headers=headers | request_header(update_id),
        json=updated_payload,
    )
    updated_replay = await client.put(
        f"/meal-plans/{plan_id}",
        headers=headers | request_header(update_id),
        json=updated_payload,
    )
    assert updated.status_code == 200
    assert updated_replay.json() == updated.json()
    assert updated.json()["name"] == "Rencana dua"
    assert len((await client.get("/meal-plans", headers=headers)).json()) == 1

    delete_id = str(uuid4())
    assert (
        await client.delete(
            f"/meal-plans/{plan_id}", headers=headers | request_header(delete_id)
        )
    ).status_code == 204
    assert (
        await client.delete(
            f"/meal-plans/{plan_id}", headers=headers | request_header(delete_id)
        )
    ).status_code == 204
    assert (await client.get("/meal-plans", headers=headers)).json() == []


async def test_client_request_id_is_scoped_per_user(client, db_session):
    headers_a = await seeded(client, db_session, "idem-a@example.com")
    headers_b = auth_header(await register(client, "idem-b@example.com"))
    shared_id = str(uuid4())

    added_a = await client.post(
        "/pantry",
        headers=headers_a | request_header(shared_id),
        json={"name": "Kangkung", "quantity": "1", "unit": "iket"},
    )
    added_b = await client.post(
        "/pantry",
        headers=headers_b | request_header(shared_id),
        json={"name": "Kangkung", "quantity": "2", "unit": "iket"},
    )
    assert added_a.status_code == 201
    assert added_b.status_code == 201
    assert added_a.json()["id"] != added_b.json()["id"]
    assert await pantry_quantity(client, headers_a, "Kangkung") == "1.000"
    assert await pantry_quantity(client, headers_b, "Kangkung") == "2.000"

    replay_b = await client.post(
        "/pantry",
        headers=headers_b | request_header(shared_id),
        json={"name": "Kangkung", "quantity": "2", "unit": "iket"},
    )
    assert replay_b.json()["id"] == added_b.json()["id"]
    assert await pantry_quantity(client, headers_b, "Kangkung") == "2.000"


async def test_invalid_client_request_id_returns_400(client, db_session):
    headers = await seeded(client, db_session, "idem-invalid@example.com")
    response = await client.post(
        "/pantry",
        headers=headers | request_header("bukan-uuid"),
        json={"name": "Kangkung", "quantity": "1", "unit": "iket"},
    )
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "invalid_client_request_id"


async def test_catalog_and_featured_are_browsable_without_account(client, db_session):
    headers = await seeded(client, db_session, "browse@example.com")
    recipe = (await client.get("/recipes", headers=headers)).json()[0]

    anonymous_ingredients = await client.get("/ingredients")
    anonymous_recipes = await client.get("/recipes")
    anonymous_recommendations = await client.get("/recipes/recommendations")
    anonymous_detail = await client.get(f"/recipes/{recipe['id']}")
    anonymous_featured = await client.get("/recipes/featured")
    assert anonymous_ingredients.status_code == 200
    assert all(not row["personal"] for row in anonymous_ingredients.json())
    assert anonymous_recipes.status_code == 200
    assert anonymous_recommendations.status_code == 200
    assert anonymous_recommendations.json()[0]["score"] == 0
    assert anonymous_detail.status_code == 200
    assert anonymous_featured.status_code == 200
    assert anonymous_featured.json()["is_favorite"] is False
    assert anonymous_featured.json()["favorite_count"] == 0

    bad_bearer = {"Authorization": "Bearer token-tidak-valid"}
    assert (await client.get("/recipes/featured", headers=bad_bearer)).status_code == 401
    assert (await client.get("/ingredients", headers=bad_bearer)).status_code == 401

    favorited = await client.put(f"/recipes/{recipe['id']}/favorite", headers=headers)
    assert favorited.status_code == 200
    featured = await client.get("/recipes/featured")
    assert featured.json()["id"] == recipe["id"]
    assert featured.json()["favorite_count"] == 1
    assert featured.json()["is_favorite"] is False
    authenticated = await client.get("/recipes/featured", headers=headers)
    assert authenticated.json()["is_favorite"] is True

    assert (
        await client.get("/pantry", headers={"Authorization": "Bearer token-tidak-valid"})
    ).status_code == 401
    assert (await client.get("/pantry")).status_code == 401
