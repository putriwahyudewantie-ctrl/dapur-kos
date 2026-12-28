from datetime import date, timedelta

from sqlalchemy import select

from app.models.ingredient import Ingredient
from app.seed import seed

PASSWORD = "rahasia123"


def auth_header(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


async def register(client, email: str) -> str:
    response = await client.post(
        "/auth/register",
        json={"email": email, "password": PASSWORD, "name": "Koki"},
    )
    assert response.status_code == 201
    return response.json()["token"]


async def seeded(client, db_session, email: str = "domain@example.com"):
    await seed(db_session)
    token = await register(client, email)
    return auth_header(token)


async def test_pantry_normalizes_units_and_is_scoped(client, db_session):
    headers = await seeded(client, db_session, "pantry-a@example.com")
    other_headers = await register(client, "pantry-b@example.com")
    other_headers = auth_header(other_headers)

    created = await client.post(
        "/pantry",
        headers=headers,
        json={"name": "Kangkung", "quantity": "1", "unit": "iket"},
    )
    assert created.status_code == 201
    assert created.json()["quantity"] == "1.000"
    assert created.json()["quantity_base"] == "100.000"
    assert created.json()["base_unit"] == "gram"

    own = await client.get("/pantry", headers=headers)
    other = await client.get("/pantry", headers=other_headers)
    assert [item["name"] for item in own.json()] == ["Kangkung"]
    assert other.json() == []


async def test_personal_ingredient_is_private_and_not_used_for_recipes(
    client, db_session
):
    headers = await seeded(client, db_session, "personal@example.com")
    added = await client.post(
        "/pantry",
        headers=headers,
        json={
            "name": "Saus racikan Dewantie",
            "quantity": "1",
            "unit": "botol",
            "personal": True,
        },
    )
    assert added.status_code == 201
    assert added.json()["personal"] is True

    catalog = await client.get("/ingredients?q=saus", headers=headers)
    assert [item["name"] for item in catalog.json()] == ["Saus racikan Dewantie"]
    recipes = await client.get("/recipes/recommendations", headers=headers)
    assert all(
        "Saus racikan Dewantie" not in recipe["missing_ingredients"]
        for recipe in recipes.json()
    )


async def test_plan_preview_is_cumulative_and_does_not_change_pantry(
    client, db_session
):
    headers = await seeded(client, db_session, "planner@example.com")
    ingredients = (
        await db_session.scalars(
            select(Ingredient).where(
                Ingredient.owner_id.is_(None),
                Ingredient.name.in_(["Telur", "Kangkung", "Wortel", "Bawang putih", "Cabe"]),
            )
        )
    ).all()
    quantities = {
        "Telur": ("2", "butir"),
        "Kangkung": ("1", "iket"),
        "Wortel": ("1", "buah"),
        "Bawang putih": ("2", "siung"),
        "Cabe": ("2", "buah"),
    }
    for ingredient in ingredients:
        quantity, unit = quantities[ingredient.name]
        response = await client.post(
            "/pantry",
            headers=headers,
            json={"name": ingredient.name, "quantity": quantity, "unit": unit},
        )
        assert response.status_code == 201
    recipe = (await client.get("/recipes", headers=headers)).json()[0]
    start = date.today()
    preview = await client.post(
        "/meal-plans/preview",
        headers=headers,
        json={
            "start_date": start.isoformat(),
            "horizon_days": 3,
            "entries": [
                {"entry_date": start.isoformat(), "recipe_id": recipe["id"], "servings": 2},
                {
                    "entry_date": (start + timedelta(days=1)).isoformat(),
                    "recipe_id": recipe["id"],
                    "servings": 2,
                },
            ],
        },
    )
    assert preview.status_code == 200
    assert preview.json()[0]["needs_restock"] is False
    assert preview.json()[1]["needs_restock"] is True
    pantry = await client.get("/pantry", headers=headers)
    assert next(row for row in pantry.json() if row["name"] == "Telur")["quantity"] == "2.000"


async def test_cooked_log_deducts_and_undo_restores_once(client, db_session):
    headers = await seeded(client, db_session, "cooked@example.com")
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
    recipes = await client.get("/recipes", headers=headers)
    recipe = next(row for row in recipes.json() if row["title"] == "Telur Dadar Sayur")

    cooked = await client.post(
        "/cooked-logs",
        headers=headers,
        json={"recipe_id": recipe["id"], "servings": 2},
    )
    assert cooked.status_code == 201
    log_id = cooked.json()["id"]
    pantry = await client.get("/pantry", headers=headers)
    assert next(row for row in pantry.json() if row["name"] == "Telur")["quantity"] == "2.000"

    undone = await client.post(f"/cooked-logs/{log_id}/undo", headers=headers)
    assert undone.status_code == 200
    pantry = await client.get("/pantry", headers=headers)
    assert next(row for row in pantry.json() if row["name"] == "Telur")["quantity"] == "4.000"
    repeated = await client.post(f"/cooked-logs/{log_id}/undo", headers=headers)
    assert repeated.status_code == 409


async def test_saved_plans_are_scoped_and_return_entry_ids(client, db_session):
    headers = await seeded(client, db_session, "plan-owner@example.com")
    other_headers = auth_header(await register(client, "plan-other@example.com"))
    recipes = await client.get("/recipes", headers=headers)
    recipe_id = recipes.json()[0]["id"]
    start = date.today()
    payload = {
        "name": "Tiga hari",
        "start_date": start.isoformat(),
        "horizon_days": 3,
        "entries": [
            {
                "entry_date": start.isoformat(),
                "recipe_id": recipe_id,
                "servings": 2,
            }
        ],
    }
    created = await client.post("/meal-plans", headers=headers, json=payload)
    assert created.status_code == 201
    assert created.json()["name"] == "Tiga hari"
    assert created.json()["status"] == "active"
    assert created.json()["entries"][0]["id"]
    assert created.json()["simulation"][0]["entry_date"] == start.isoformat()

    draft_payload = {
        **payload,
        "name": "Draf lima hari",
        "horizon_days": 5,
        "status": "draft",
    }
    draft = await client.post("/meal-plans", headers=headers, json=draft_payload)
    assert draft.status_code == 201
    assert draft.json()["status"] == "draft"

    promoted = await client.put(
        f"/meal-plans/{draft.json()['id']}",
        headers=headers,
        json={**draft_payload, "status": "active"},
    )
    assert promoted.status_code == 200
    assert promoted.json()["status"] == "active"

    hidden = await client.get(
        f"/meal-plans/{created.json()['id']}", headers=other_headers
    )
    assert hidden.status_code == 404
    deleted = await client.delete(
        f"/meal-plans/{created.json()['id']}", headers=headers
    )
    assert deleted.status_code == 204
    deleted_draft = await client.delete(
        f"/meal-plans/{draft.json()['id']}", headers=headers
    )
    assert deleted_draft.status_code == 204


async def test_ingredients_expose_available_conversion_units(client, db_session):
    headers = await seeded(client, db_session, "units@example.com")
    catalog = (await client.get("/ingredients", headers=headers)).json()
    kangkung = next(row for row in catalog if row["name"] == "Kangkung")
    madu = next(row for row in catalog if row["name"] == "Madu")
    assert "gram" in kangkung["available_units"]
    assert "iket" in kangkung["available_units"]
    assert "kilogram" in kangkung["available_units"]
    assert "mililiter" in madu["available_units"]
    assert "sdm" in madu["available_units"]
    assert "liter" in madu["available_units"]


async def test_profile_update(client, db_session):
    headers = await seeded(client, db_session, "profile@example.com")
    profile = await client.patch(
        "/users/me",
        headers=headers,
        json={"name": "Dewantie", "email": "Dewantie@example.com"},
    )
    assert profile.status_code == 200
    assert profile.json()["email"] == "dewantie@example.com"
    assert profile.json()["email_verified"] is False


async def test_canonical_name_recognition_preserves_bottle_unit(client, db_session):
    headers = await seeded(client, db_session, "canonical@example.com")

    catalog = await client.post(
        "/pantry",
        headers=headers,
        json={"name": "Madu", "quantity": "7", "unit": "mililiter"},
    )
    assert catalog.status_code == 201
    assert catalog.json()["name"] == "Madu"
    assert catalog.json()["base_unit"] == "mililiter"

    spaced = await client.post(
        "/pantry",
        headers=headers,
        json={"name": "M adu", "quantity": "3", "unit": "sdm", "personal": True},
    )
    assert spaced.status_code == 201
    assert spaced.json()["name"] == "Madu"
    assert spaced.json()["personal"] is False
    assert spaced.json()["quantity_base"] == "52.000"

    bottle = await client.post(
        "/pantry",
        headers=headers,
        json={"name": "madu", "quantity": "3", "unit": "botol", "personal": True},
    )
    assert bottle.status_code == 201
    assert bottle.json()["unit"] == "botol"
    assert bottle.json()["base_unit"] == "botol"
    assert bottle.json()["quantity"] == "3.000"
    assert bottle.json()["personal"] is True

    found = await client.get("/ingredients?q=M%20adu", headers=headers)
    assert "Madu" in [row["name"] for row in found.json()]

    pantry = (await client.get("/pantry", headers=headers)).json()
    assert all(row["unit"] != "liter" for row in pantry)
    assert {row["name"].lower() for row in pantry} == {"madu"}
