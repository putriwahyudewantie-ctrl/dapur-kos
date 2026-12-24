import re
from datetime import timedelta

from sqlalchemy import update

from app.core.config import get_settings
from app.models.auth import AuthSession, AuthVerification
from app.models.base import utcnow

PASSWORD = "rahasia123"


def auth_header(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


def extract_token(text: str) -> str:
    match = re.search(r"token=([A-Za-z0-9_\-]+)", text)
    assert match is not None
    return match.group(1)


def extract_otp(text: str) -> str:
    match = re.search(r"Kode verifikasi kamu: (\d{6})", text)
    assert match is not None
    return match.group(1)


async def register(client, email: str = "koki@example.com"):
    return await client.post(
        "/auth/register",
        json={"email": email, "password": PASSWORD, "name": "Koki"},
    )


async def test_register_session_and_logout(client):
    response = await register(client)
    assert response.status_code == 201
    payload = response.json()
    assert payload["user"]["email"] == "koki@example.com"
    assert payload["user"]["email_verified"] is False
    token = payload["token"]

    session_response = await client.get("/auth/session", headers=auth_header(token))
    assert session_response.status_code == 200
    assert session_response.json()["user"]["email"] == "koki@example.com"

    logout_response = await client.post("/auth/logout", headers=auth_header(token))
    assert logout_response.status_code == 204

    after_logout = await client.get("/auth/session", headers=auth_header(token))
    assert after_logout.status_code == 401


async def test_register_duplicate_email(client):
    first = await register(client)
    assert first.status_code == 201
    second = await register(client)
    assert second.status_code == 409
    assert second.json()["error"]["code"] == "email_already_registered"


async def test_login_wrong_and_correct_password(client):
    await register(client)

    wrong = await client.post(
        "/auth/login",
        json={"email": "koki@example.com", "password": "salah-password"},
    )
    assert wrong.status_code == 401
    assert wrong.json()["error"]["code"] == "invalid_credentials"

    unknown = await client.post(
        "/auth/login",
        json={"email": "tidak-ada@example.com", "password": "salah-password"},
    )
    assert unknown.status_code == 401
    assert unknown.json()["error"]["message"] == wrong.json()["error"]["message"]

    correct = await client.post(
        "/auth/login",
        json={"email": "koki@example.com", "password": PASSWORD},
    )
    assert correct.status_code == 200
    assert correct.json()["token"]


async def test_expired_session_rejected(client, db_session):
    response = await register(client)
    token = response.json()["token"]
    past = utcnow() - timedelta(days=1)
    await db_session.execute(
        update(AuthSession).values(expires_at=past, absolute_expires_at=past)
    )
    await db_session.commit()

    rejected = await client.get("/auth/session", headers=auth_header(token))
    assert rejected.status_code == 401


async def test_magic_link_single_use(client, sender):
    request = await client.post(
        "/auth/magic-link/request", json={"email": "baru@example.com"}
    )
    assert request.status_code == 202
    token = extract_token(sender.sent[-1]["text"])

    verified = await client.post("/auth/magic-link/verify", json={"token": token})
    assert verified.status_code == 200
    assert verified.json()["user"]["email"] == "baru@example.com"
    assert verified.json()["user"]["email_verified"] is True

    replay = await client.post("/auth/magic-link/verify", json={"token": token})
    assert replay.status_code == 400
    assert replay.json()["error"]["code"] == "invalid_token"


async def test_otp_attempts_and_single_use(client, sender):
    request = await client.post(
        "/auth/otp/request", json={"email": "otp@example.com", "purpose": "sign-in"}
    )
    assert request.status_code == 202
    code = extract_otp(sender.sent[-1]["text"])

    wrong = await client.post(
        "/auth/otp/verify",
        json={"email": "otp@example.com", "code": "000000", "purpose": "sign-in"},
    )
    assert wrong.status_code == 400

    correct = await client.post(
        "/auth/otp/verify",
        json={"email": "otp@example.com", "code": code, "purpose": "sign-in"},
    )
    assert correct.status_code == 200
    assert correct.json()["token"]

    replay = await client.post(
        "/auth/otp/verify",
        json={"email": "otp@example.com", "code": code, "purpose": "sign-in"},
    )
    assert replay.status_code == 400


async def test_email_verification(client, sender):
    response = await register(client)
    token = response.json()["token"]
    code = extract_otp(sender.sent[-1]["text"])
    assert sender.sent[-1]["html"] is not None
    assert code in sender.sent[-1]["html"]

    verified = await client.post(
        "/auth/otp/verify",
        json={"email": "koki@example.com", "code": code, "purpose": "email-verification"},
    )
    assert verified.status_code == 200
    assert verified.json()["email_verified"] is True

    replay = await client.post(
        "/auth/otp/verify",
        json={"email": "koki@example.com", "code": code, "purpose": "email-verification"},
    )
    assert replay.status_code == 400

    session_response = await client.get("/auth/session", headers=auth_header(token))
    assert session_response.json()["user"]["email_verified"] is True


async def test_password_reset_revokes_sessions(client, sender):
    response = await register(client)
    old_token = response.json()["token"]

    forgot = await client.post(
        "/auth/password/forgot", json={"email": "koki@example.com"}
    )
    assert forgot.status_code == 202
    reset_token = extract_token(sender.sent[-1]["text"])

    reset = await client.post(
        "/auth/password/reset",
        json={"token": reset_token, "new_password": "password-baru"},
    )
    assert reset.status_code == 200

    revoked = await client.get("/auth/session", headers=auth_header(old_token))
    assert revoked.status_code == 401

    old_login = await client.post(
        "/auth/login", json={"email": "koki@example.com", "password": PASSWORD}
    )
    assert old_login.status_code == 401

    new_login = await client.post(
        "/auth/login",
        json={"email": "koki@example.com", "password": "password-baru"},
    )
    assert new_login.status_code == 200


async def test_forgot_password_unknown_email_is_uniform(client):
    response = await client.post(
        "/auth/password/forgot", json={"email": "tidak-ada@example.com"}
    )
    assert response.status_code == 202
    assert response.json() == {"status": True}


async def test_login_rate_limit(client):
    for _ in range(3):
        response = await client.post(
            "/auth/login",
            json={"email": "koki@example.com", "password": "salah-password"},
        )
        assert response.status_code == 401
    limited = await client.post(
        "/auth/login",
        json={"email": "koki@example.com", "password": "salah-password"},
    )
    assert limited.status_code == 429
    assert limited.headers["Retry-After"]


async def test_google_authorize_requires_config(client, monkeypatch):
    monkeypatch.setenv("GOOGLE_CLIENT_ID", "")
    monkeypatch.setenv("GOOGLE_CLIENT_SECRET", "")
    monkeypatch.setenv("GOOGLE_REDIRECT_URI", "")
    get_settings.cache_clear()
    try:
        response = await client.post("/auth/google/authorize")
    finally:
        get_settings.cache_clear()
    assert response.status_code == 503
    assert response.json()["error"]["code"] == "oauth_not_configured"


async def test_google_authorize_builds_pkce_url(client, monkeypatch):
    monkeypatch.setenv("GOOGLE_CLIENT_ID", "client-id")
    monkeypatch.setenv("GOOGLE_CLIENT_SECRET", "client-secret")
    monkeypatch.setenv(
        "GOOGLE_REDIRECT_URI", "http://localhost:8000/auth/google/callback"
    )
    get_settings.cache_clear()
    try:
        response = await client.post("/auth/google/authorize")
    finally:
        get_settings.cache_clear()
    assert response.status_code == 200
    url = response.json()["authorization_url"]
    assert url.startswith("https://accounts.google.com/o/oauth2/v2/auth?")
    assert "code_challenge_method=S256" in url
    assert "state=" in url


async def test_google_callback_invalid_state_redirects(client):
    response = await client.get(
        "/auth/google/callback",
        params={"code": "abc", "state": "bogus"},
        follow_redirects=False,
    )
    assert response.status_code == 307
    assert "error=" in response.headers["location"]


async def test_google_exchange_invalid_code(client):
    response = await client.post("/auth/google/exchange", json={"code": "bogus"})
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "invalid_token"


async def test_magic_link_expired(client, sender, db_session):
    await client.post("/auth/magic-link/request", json={"email": "exp@example.com"})
    token = extract_token(sender.sent[-1]["text"])
    await db_session.execute(
        update(AuthVerification).values(expires_at=utcnow() - timedelta(minutes=1))
    )
    await db_session.commit()

    response = await client.post("/auth/magic-link/verify", json={"token": token})
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "invalid_token"


async def test_change_password_revokes_other_sessions(client):
    first = await register(client)
    first_token = first.json()["token"]
    second = await client.post(
        "/auth/login", json={"email": "koki@example.com", "password": PASSWORD}
    )
    second_token = second.json()["token"]

    wrong = await client.post(
        "/auth/password/change",
        headers=auth_header(first_token),
        json={"current_password": "salah-password", "new_password": "password-baru"},
    )
    assert wrong.status_code == 401

    changed = await client.post(
        "/auth/password/change",
        headers=auth_header(first_token),
        json={
            "current_password": PASSWORD,
            "new_password": "password-baru",
            "revoke_other_sessions": True,
        },
    )
    assert changed.status_code == 200

    kept = await client.get("/auth/session", headers=auth_header(first_token))
    assert kept.status_code == 200
    revoked = await client.get("/auth/session", headers=auth_header(second_token))
    assert revoked.status_code == 401


async def test_session_listing_revoke_and_logout_all(client):
    first = await register(client)
    first_token = first.json()["token"]
    second = await client.post(
        "/auth/login", json={"email": "koki@example.com", "password": PASSWORD}
    )
    second_token = second.json()["token"]

    listing = await client.get("/auth/sessions", headers=auth_header(first_token))
    assert listing.status_code == 200
    sessions = listing.json()
    assert len(sessions) == 2

    current = await client.get("/auth/session", headers=auth_header(first_token))
    current_id = current.json()["session"]["id"]
    target = next(item["id"] for item in sessions if item["id"] != current_id)

    revoked = await client.post(
        "/auth/sessions/revoke",
        headers=auth_header(first_token),
        json={"session_id": target},
    )
    assert revoked.status_code == 204
    assert (
        await client.get("/auth/session", headers=auth_header(second_token))
    ).status_code == 401

    logout_all = await client.post("/auth/logout-all", headers=auth_header(first_token))
    assert logout_all.status_code == 204
    assert (
        await client.get("/auth/session", headers=auth_header(first_token))
    ).status_code == 401
