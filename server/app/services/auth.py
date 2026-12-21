import base64
import hashlib
import hmac
import json
import logging
import uuid
from datetime import timedelta
from typing import Literal
from urllib.parse import urlencode

import httpx
import jwt
from jwt import PyJWKClient
from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession
from starlette.concurrency import run_in_threadpool

from app.core.config import get_settings
from app.core.email import EmailSender, render_email
from app.core.exceptions import (
    AppError,
    EmailAlreadyRegisteredError,
    InvalidCredentialsError,
    InvalidTokenError,
    NotFoundError,
    OAuthNotConfiguredError,
    TooManyAttemptsError,
)
from app.core.security import (
    generate_otp,
    generate_token,
    hash_otp,
    hash_password,
    hash_token,
    password_needs_rehash,
    verify_password,
)
from app.models.auth import AuthAccount, AuthSession, AuthVerification
from app.models.base import utcnow
from app.models.user import User

logger = logging.getLogger(__name__)

PASSWORD_MIN_LENGTH = 8
PASSWORD_MAX_LENGTH = 128
PROVIDER_CREDENTIAL = "credential"
PROVIDER_GOOGLE = "google"
PURPOSE_EMAIL_VERIFICATION = "email_verification"
PURPOSE_MAGIC_LINK = "magic_link"
PURPOSE_PASSWORD_RESET = "password_reset"
PURPOSE_OAUTH_STATE = "oauth_state"
PURPOSE_OAUTH_CODE = "oauth_code"
OTP_PURPOSES = {
    "sign-in": "otp_sign_in",
    "email-verification": "otp_email_verification",
}
OtpPurpose = Literal["sign-in", "email-verification"]
GOOGLE_AUTHORIZATION_ENDPOINT = "https://accounts.google.com/o/oauth2/v2/auth"
GOOGLE_TOKEN_ENDPOINT = "https://oauth2.googleapis.com/token"
GOOGLE_JWKS_URL = "https://www.googleapis.com/oauth2/v3/certs"
GOOGLE_ISSUERS = ["https://accounts.google.com", "accounts.google.com"]
GOOGLE_SCOPES = "openid email profile"
_google_jwks_client = PyJWKClient(GOOGLE_JWKS_URL, cache_keys=True)


def normalize_email(email: str) -> str:
    return email.strip().lower()


def validate_password(password: str) -> None:
    if len(password) < PASSWORD_MIN_LENGTH:
        raise AppError(f"Password minimal {PASSWORD_MIN_LENGTH} karakter")
    if len(password) > PASSWORD_MAX_LENGTH:
        raise AppError(f"Password maksimal {PASSWORD_MAX_LENGTH} karakter")


async def find_user_by_email(session: AsyncSession, email: str) -> User | None:
    return await session.scalar(
        select(User).where(User.email == normalize_email(email))
    )


async def find_credential_account(
    session: AsyncSession, user_id: uuid.UUID
) -> AuthAccount | None:
    return await session.scalar(
        select(AuthAccount).where(
            AuthAccount.user_id == user_id,
            AuthAccount.provider == PROVIDER_CREDENTIAL,
        )
    )


async def create_session(
    session: AsyncSession,
    user_id: uuid.UUID,
    ip_address: str | None,
    user_agent: str | None,
) -> tuple[str, AuthSession]:
    settings = get_settings()
    now = utcnow()
    token = generate_token()
    session_row = AuthSession(
        user_id=user_id,
        token_hash=hash_token(token),
        expires_at=now + timedelta(days=settings.session_expire_days),
        absolute_expires_at=now + timedelta(days=settings.session_absolute_days),
        ip_address=ip_address,
        user_agent=user_agent,
    )
    session.add(session_row)
    await session.flush()
    return token, session_row


async def resolve_session(
    session: AsyncSession, token: str
) -> tuple[AuthSession, User] | None:
    result = await session.execute(
        select(AuthSession, User)
        .join(User, User.id == AuthSession.user_id)
        .where(AuthSession.token_hash == hash_token(token))
    )
    row = result.first()
    if row is None:
        return None
    session_row, user = row
    now = utcnow()
    if session_row.expires_at <= now or session_row.absolute_expires_at <= now:
        await session.delete(session_row)
        await session.commit()
        return None
    settings = get_settings()
    ttl = timedelta(days=settings.session_expire_days)
    update_age = timedelta(hours=settings.session_update_age_hours)
    if session_row.expires_at - ttl + update_age <= now:
        session_row.expires_at = min(now + ttl, session_row.absolute_expires_at)
        await session.commit()
    return session_row, user


async def register(
    session: AsyncSession,
    sender: EmailSender,
    email: str,
    password: str,
    name: str | None,
    ip_address: str | None,
    user_agent: str | None,
) -> tuple[User, str, AuthSession]:
    email = normalize_email(email)
    validate_password(password)
    settings = get_settings()
    existing = await find_user_by_email(session, email)
    if existing is not None:
        await run_in_threadpool(hash_password, password)
        raise EmailAlreadyRegisteredError()
    password_hash = await run_in_threadpool(hash_password, password)
    user = User(email=email, name=name)
    session.add(user)
    await session.flush()
    session.add(
        AuthAccount(
            user_id=user.id,
            provider=PROVIDER_CREDENTIAL,
            provider_account_id=str(user.id),
            password_hash=password_hash,
        )
    )
    token, session_row = await create_session(session, user.id, ip_address, user_agent)
    verification_token = await create_verification(
        session,
        email,
        PURPOSE_EMAIL_VERIFICATION,
        settings.email_verification_expire_minutes,
    )
    await session.commit()
    await session.refresh(user)
    await send_verification_email(sender, email, verification_token, user.name)
    return user, token, session_row


async def login(
    session: AsyncSession,
    email: str,
    password: str,
    ip_address: str | None,
    user_agent: str | None,
) -> tuple[User, str, AuthSession]:
    email = normalize_email(email)
    result = await session.execute(
        select(User, AuthAccount)
        .join(AuthAccount, AuthAccount.user_id == User.id)
        .where(
            User.email == email,
            AuthAccount.provider == PROVIDER_CREDENTIAL,
        )
    )
    row = result.first()
    if row is None:
        await run_in_threadpool(verify_password, password, None)
        raise InvalidCredentialsError()
    user, account = row
    verified = await run_in_threadpool(verify_password, password, account.password_hash)
    if not verified:
        raise InvalidCredentialsError()
    if account.password_hash and password_needs_rehash(account.password_hash):
        account.password_hash = await run_in_threadpool(hash_password, password)
    token, session_row = await create_session(session, user.id, ip_address, user_agent)
    await session.commit()
    return user, token, session_row


async def revoke_session(session: AsyncSession, session_row: AuthSession) -> None:
    await session.delete(session_row)
    await session.commit()


async def revoke_all_sessions(session: AsyncSession, user_id: uuid.UUID) -> None:
    await session.execute(delete(AuthSession).where(AuthSession.user_id == user_id))
    await session.commit()


async def list_sessions(session: AsyncSession, user_id: uuid.UUID) -> list[AuthSession]:
    result = await session.scalars(
        select(AuthSession)
        .where(
            AuthSession.user_id == user_id,
            AuthSession.expires_at > utcnow(),
            AuthSession.absolute_expires_at > utcnow(),
        )
        .order_by(AuthSession.created_at.desc())
    )
    return list(result.all())


async def revoke_session_by_id(
    session: AsyncSession, user_id: uuid.UUID, session_id: uuid.UUID
) -> None:
    session_row = await session.get(AuthSession, session_id)
    if session_row is None or session_row.user_id != user_id:
        raise NotFoundError("Sesi tidak ditemukan")
    await session.delete(session_row)
    await session.commit()


async def create_verification(
    session: AsyncSession,
    identifier: str,
    purpose: str,
    expires_minutes: int,
    token: str | None = None,
    data: str | None = None,
) -> str:
    await session.execute(
        delete(AuthVerification).where(
            AuthVerification.identifier == identifier,
            AuthVerification.purpose == purpose,
        )
    )
    token = token or generate_token()
    session.add(
        AuthVerification(
            identifier=identifier,
            token_hash=hash_token(token),
            purpose=purpose,
            data=data,
            expires_at=utcnow() + timedelta(minutes=expires_minutes),
        )
    )
    return token


async def consume_verification(
    session: AsyncSession,
    token: str,
    purpose: str,
    identifier: str | None = None,
) -> AuthVerification:
    statement = (
        select(AuthVerification)
        .where(
            AuthVerification.token_hash == hash_token(token),
            AuthVerification.purpose == purpose,
            AuthVerification.consumed_at.is_(None),
        )
        .with_for_update()
    )
    if identifier is not None:
        statement = statement.where(AuthVerification.identifier == identifier)
    row = await session.scalar(statement)
    if row is None or row.expires_at <= utcnow():
        raise InvalidTokenError()
    row.consumed_at = utcnow()
    return row


async def send_verification_email(
    sender: EmailSender, email: str, token: str, user_name: str | None = None
) -> None:
    settings = get_settings()
    link = f"{settings.mobile_deep_link_base}/verify-email?token={token}"
    html = render_email(
        "verify_email.html",
        user_name=user_name,
        action_url=link,
        expires_minutes=settings.email_verification_expire_minutes,
    )
    try:
        await sender.send(
            email,
            "Verifikasi email Dapur Kos",
            f"Buka tautan ini untuk memverifikasi email: {link}",
            html,
        )
    except Exception:
        logger.exception("Gagal mengirim email verifikasi")


async def request_email_verification(
    session: AsyncSession, sender: EmailSender, user: User
) -> None:
    if user.email_verified_at is not None:
        return
    settings = get_settings()
    token = await create_verification(
        session,
        user.email,
        PURPOSE_EMAIL_VERIFICATION,
        settings.email_verification_expire_minutes,
    )
    await session.commit()
    await send_verification_email(sender, user.email, token, user.name)


async def verify_email(session: AsyncSession, token: str) -> User:
    row = await consume_verification(session, token, PURPOSE_EMAIL_VERIFICATION)
    user = await find_user_by_email(session, row.identifier)
    if user is None:
        raise InvalidTokenError()
    user.email_verified_at = utcnow()
    await session.commit()
    return user


async def request_magic_link(
    session: AsyncSession, sender: EmailSender, email: str, name: str | None
) -> None:
    email = normalize_email(email)
    settings = get_settings()
    token = await create_verification(
        session,
        email,
        PURPOSE_MAGIC_LINK,
        settings.magic_link_expire_minutes,
    )
    await session.commit()
    link = f"{settings.mobile_deep_link_base}/magic-link?token={token}"
    html = render_email(
        "magic_link.html",
        user_name=name,
        action_url=link,
        expires_minutes=settings.magic_link_expire_minutes,
    )
    await sender.send(
        email,
        "Masuk ke Dapur Kos",
        f"Buka tautan ini untuk masuk: {link}",
        html,
    )


async def consume_magic_link(
    session: AsyncSession,
    token: str,
    ip_address: str | None,
    user_agent: str | None,
) -> tuple[User, str, AuthSession]:
    row = await consume_verification(session, token, PURPOSE_MAGIC_LINK)
    user = await find_user_by_email(session, row.identifier)
    if user is None:
        user = User(email=row.identifier, email_verified_at=utcnow())
        session.add(user)
        await session.flush()
    elif user.email_verified_at is None:
        user.email_verified_at = utcnow()
        await session.flush()
    session_token, session_row = await create_session(
        session, user.id, ip_address, user_agent
    )
    await session.commit()
    return user, session_token, session_row


async def request_otp(
    session: AsyncSession, sender: EmailSender, email: str, purpose: OtpPurpose
) -> None:
    email = normalize_email(email)
    settings = get_settings()
    purpose_key = OTP_PURPOSES[purpose]
    await session.execute(
        delete(AuthVerification).where(
            AuthVerification.identifier == email,
            AuthVerification.purpose == purpose_key,
        )
    )
    code = generate_otp()
    session.add(
        AuthVerification(
            identifier=email,
            token_hash=hash_otp(email, code),
            purpose=purpose_key,
            expires_at=utcnow() + timedelta(minutes=settings.otp_expire_minutes),
        )
    )
    await session.commit()
    html = render_email(
        "otp.html",
        otp_code=code,
        expires_minutes=settings.otp_expire_minutes,
    )
    await sender.send(
        email,
        "Kode OTP Dapur Kos",
        f"Kode verifikasi kamu: {code}. Berlaku {settings.otp_expire_minutes} menit.",
        html,
    )


async def verify_otp(
    session: AsyncSession,
    email: str,
    code: str,
    purpose: OtpPurpose,
    ip_address: str | None,
    user_agent: str | None,
) -> tuple[User, str | None, AuthSession | None]:
    email = normalize_email(email)
    settings = get_settings()
    purpose_key = OTP_PURPOSES[purpose]
    row = await session.scalar(
        select(AuthVerification)
        .where(
            AuthVerification.identifier == email,
            AuthVerification.purpose == purpose_key,
            AuthVerification.consumed_at.is_(None),
        )
        .order_by(AuthVerification.created_at.desc())
        .limit(1)
        .with_for_update()
    )
    if row is None or row.expires_at <= utcnow():
        raise InvalidTokenError("Kode salah atau sudah kedaluwarsa")
    if row.attempts >= settings.otp_max_attempts:
        raise TooManyAttemptsError()
    if not hmac.compare_digest(row.token_hash, hash_otp(email, code)):
        row.attempts += 1
        await session.commit()
        raise InvalidTokenError("Kode salah atau sudah kedaluwarsa")
    row.consumed_at = utcnow()
    user = await find_user_by_email(session, email)
    if purpose == "email-verification":
        if user is None:
            raise InvalidTokenError()
        user.email_verified_at = utcnow()
        await session.commit()
        return user, None, None
    if user is None:
        user = User(email=email, email_verified_at=utcnow())
        session.add(user)
        await session.flush()
    token, session_row = await create_session(session, user.id, ip_address, user_agent)
    await session.commit()
    return user, token, session_row


async def request_password_reset(
    session: AsyncSession, sender: EmailSender, email: str
) -> None:
    email = normalize_email(email)
    settings = get_settings()
    user = await find_user_by_email(session, email)
    if user is None:
        hash_token(generate_token())
        return
    token = await create_verification(
        session,
        email,
        PURPOSE_PASSWORD_RESET,
        settings.password_reset_expire_minutes,
    )
    await session.commit()
    link = f"{settings.mobile_deep_link_base}/reset-password?token={token}"
    html = render_email(
        "password_reset.html",
        user_name=user.name,
        action_url=link,
        expires_minutes=settings.password_reset_expire_minutes,
    )
    await sender.send(
        email,
        "Reset password Dapur Kos",
        f"Buka tautan ini untuk mengatur ulang password: {link}",
        html,
    )


async def reset_password(session: AsyncSession, token: str, new_password: str) -> User:
    validate_password(new_password)
    row = await consume_verification(session, token, PURPOSE_PASSWORD_RESET)
    user = await find_user_by_email(session, row.identifier)
    if user is None:
        raise InvalidTokenError()
    account = await find_credential_account(session, user.id)
    if account is None:
        raise InvalidTokenError()
    account.password_hash = await run_in_threadpool(hash_password, new_password)
    await session.execute(delete(AuthSession).where(AuthSession.user_id == user.id))
    await session.commit()
    return user


async def change_password(
    session: AsyncSession,
    user: User,
    current_session_id: uuid.UUID,
    current_password: str,
    new_password: str,
    revoke_other_sessions: bool,
) -> None:
    validate_password(new_password)
    account = await find_credential_account(session, user.id)
    if account is None:
        raise InvalidTokenError()
    verified = await run_in_threadpool(
        verify_password, current_password, account.password_hash
    )
    if not verified:
        raise InvalidCredentialsError("Password saat ini salah")
    account.password_hash = await run_in_threadpool(hash_password, new_password)
    if revoke_other_sessions:
        await session.execute(
            delete(AuthSession).where(
                AuthSession.user_id == user.id,
                AuthSession.id != current_session_id,
            )
        )
    await session.commit()


def pkce_challenge(code_verifier: str) -> str:
    digest = hashlib.sha256(code_verifier.encode("ascii")).digest()
    return base64.urlsafe_b64encode(digest).rstrip(b"=").decode("ascii")


async def start_google_oauth(session: AsyncSession) -> str:
    settings = get_settings()
    if (
        not settings.google_client_id
        or not settings.google_client_secret
        or not settings.google_redirect_uri
    ):
        raise OAuthNotConfiguredError()
    code_verifier = generate_token()
    state = generate_token()
    await create_verification(
        session,
        f"oauth:google:{hash_token(state)}",
        PURPOSE_OAUTH_STATE,
        10,
        token=state,
        data=json.dumps({"code_verifier": code_verifier}),
    )
    await session.commit()
    params = {
        "client_id": settings.google_client_id,
        "redirect_uri": settings.google_redirect_uri,
        "response_type": "code",
        "scope": GOOGLE_SCOPES,
        "state": state,
        "code_challenge": pkce_challenge(code_verifier),
        "code_challenge_method": "S256",
        "access_type": "online",
        "prompt": "select_account",
    }
    return f"{GOOGLE_AUTHORIZATION_ENDPOINT}?{urlencode(params)}"


def decode_google_id_token(id_token: str, client_id: str) -> dict:
    signing_key = _google_jwks_client.get_signing_key_from_jwt(id_token)
    return jwt.decode(
        id_token,
        signing_key.key,
        algorithms=["RS256"],
        audience=client_id,
        issuer=GOOGLE_ISSUERS,
        options={"require": ["exp", "iat", "sub", "aud", "iss"]},
    )


async def exchange_google_code(
    code: str, code_verifier: str, redirect_uri: str
) -> dict:
    settings = get_settings()
    async with httpx.AsyncClient(timeout=10) as client:
        response = await client.post(
            GOOGLE_TOKEN_ENDPOINT,
            data={
                "code": code,
                "code_verifier": code_verifier,
                "client_id": settings.google_client_id,
                "client_secret": settings.google_client_secret,
                "redirect_uri": redirect_uri,
                "grant_type": "authorization_code",
            },
        )
    if response.status_code != 200:
        raise InvalidTokenError("Kode OAuth tidak valid")
    return response.json()


async def handle_google_callback(session: AsyncSession, code: str, state: str) -> str:
    settings = get_settings()
    if (
        not settings.google_client_id
        or not settings.google_client_secret
        or not settings.google_redirect_uri
    ):
        raise OAuthNotConfiguredError()
    state_row = await consume_verification(session, state, PURPOSE_OAUTH_STATE)
    await session.commit()
    state_data = json.loads(state_row.data or "{}")
    code_verifier = state_data.get("code_verifier")
    if not code_verifier:
        raise InvalidTokenError()
    tokens = await exchange_google_code(
        code, code_verifier, settings.google_redirect_uri
    )
    id_token = tokens.get("id_token")
    if not id_token:
        raise InvalidTokenError()
    claims = await run_in_threadpool(
        decode_google_id_token, id_token, settings.google_client_id
    )
    sub = claims["sub"]
    email = normalize_email(claims.get("email") or "")
    email_verified = bool(claims.get("email_verified"))
    name = claims.get("name")
    if not email:
        raise InvalidTokenError()
    account = await session.scalar(
        select(AuthAccount).where(
            AuthAccount.provider == PROVIDER_GOOGLE,
            AuthAccount.provider_account_id == sub,
        )
    )
    if account is not None:
        user = await session.get(User, account.user_id)
        if user is None:
            raise InvalidTokenError()
    else:
        user = await find_user_by_email(session, email)
        if user is not None:
            if not email_verified or user.email_verified_at is None:
                raise AppError(
                    "Email sudah terdaftar, masuk dengan cara lain lalu hubungkan akun",
                    details={"code": "account_not_linked"},
                )
            session.add(
                AuthAccount(
                    user_id=user.id,
                    provider=PROVIDER_GOOGLE,
                    provider_account_id=sub,
                )
            )
        else:
            user = User(
                email=email,
                name=name,
                email_verified_at=utcnow() if email_verified else None,
            )
            session.add(user)
            await session.flush()
            session.add(
                AuthAccount(
                    user_id=user.id,
                    provider=PROVIDER_GOOGLE,
                    provider_account_id=sub,
                )
            )
    one_time_code = generate_token()
    session.add(
        AuthVerification(
            identifier=f"oauth:{user.id}",
            token_hash=hash_token(one_time_code),
            purpose=PURPOSE_OAUTH_CODE,
            data=str(user.id),
            expires_at=utcnow() + timedelta(minutes=2),
        )
    )
    await session.commit()
    return one_time_code


async def exchange_oauth_code(
    session: AsyncSession,
    code: str,
    ip_address: str | None,
    user_agent: str | None,
) -> tuple[User, str, AuthSession]:
    row = await consume_verification(session, code, PURPOSE_OAUTH_CODE)
    if not row.data:
        raise InvalidTokenError()
    user = await session.get(User, uuid.UUID(row.data))
    if user is None:
        raise InvalidTokenError()
    token, session_row = await create_session(session, user.id, ip_address, user_agent)
    await session.commit()
    return user, token, session_row
