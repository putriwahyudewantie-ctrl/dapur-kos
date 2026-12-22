from datetime import UTC, datetime

from app.models.recipe import Recipe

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


async def add_recipe(db_session, title: str, created_at: datetime | None = None) -> Recipe:
    recipe = Recipe(title=title, servings=2)
    if created_at is not None:
        recipe.created_at = created_at
        recipe.updated_at = created_at
    db_session.add(recipe)
    await db_session.commit()
    return recipe


async def test_favorite_toggle_is_idempotent(client, db_session):
    token = await register(client, "koki@example.com")
    recipe = await add_recipe(db_session, "Telur Dadar Sayur")
    headers = auth_header(token)

    first = await client.put(f"/recipes/{recipe.id}/favorite", headers=headers)
    assert first.status_code == 200
    assert first.json()["is_favorite"] is True
    assert first.json()["favorite_count"] == 1

    second = await client.put(f"/recipes/{recipe.id}/favorite", headers=headers)
    assert second.json()["is_favorite"] is True
    assert second.json()["favorite_count"] == 1

    removed = await client.delete(f"/recipes/{recipe.id}/favorite", headers=headers)
    assert removed.json()["is_favorite"] is False
    assert removed.json()["favorite_count"] == 0

    removed_again = await client.delete(
        f"/recipes/{recipe.id}/favorite", headers=headers
    )
    assert removed_again.json()["is_favorite"] is False
    assert removed_again.json()["favorite_count"] == 0


async def test_favorites_are_scoped_per_user(client, db_session):
    token_a = await register(client, "a@example.com")
    token_b = await register(client, "b@example.com")
    recipe = await add_recipe(db_session, "Tumis Tahu Tomat")

    await client.put(f"/recipes/{recipe.id}/favorite", headers=auth_header(token_a))

    list_a = await client.get("/recipes/favorites", headers=auth_header(token_a))
    list_b = await client.get("/recipes/favorites", headers=auth_header(token_b))
    assert [item["title"] for item in list_a.json()] == ["Tumis Tahu Tomat"]
    assert list_a.json()[0]["is_favorite"] is True
    assert list_b.json() == []

    featured = await client.get("/recipes/featured", headers=auth_header(token_b))
    assert featured.json()["title"] == "Tumis Tahu Tomat"
    assert featured.json()["favorite_count"] == 1
    assert featured.json()["is_favorite"] is False


async def test_featured_uses_most_favorites_then_oldest_recipe(client, db_session):
    token_a = await register(client, "a@example.com")
    token_b = await register(client, "b@example.com")
    older = await add_recipe(
        db_session, "Telur Dadar Sayur", datetime(2026, 1, 1, tzinfo=UTC)
    )
    newer = await add_recipe(
        db_session, "Nasi Goreng Bawang", datetime(2026, 2, 1, tzinfo=UTC)
    )

    no_favorites = await client.get("/recipes/featured", headers=auth_header(token_a))
    assert no_favorites.json()["title"] == "Telur Dadar Sayur"

    await client.put(f"/recipes/{newer.id}/favorite", headers=auth_header(token_a))
    await client.put(f"/recipes/{newer.id}/favorite", headers=auth_header(token_b))
    await client.put(f"/recipes/{older.id}/favorite", headers=auth_header(token_a))

    featured = await client.get("/recipes/featured", headers=auth_header(token_a))
    assert featured.json()["title"] == "Nasi Goreng Bawang"
    assert featured.json()["favorite_count"] == 2


async def test_favorite_requires_auth_and_known_recipe(client, db_session):
    recipe = await add_recipe(db_session, "Pancake Pisang Madu")

    unauthenticated = await client.put(f"/recipes/{recipe.id}/favorite")
    assert unauthenticated.status_code == 401

    token = await register(client, "koki@example.com")
    unknown = await client.put(
        "/recipes/00000000-0000-0000-0000-000000000000/favorite",
        headers=auth_header(token),
    )
    assert unknown.status_code == 404
