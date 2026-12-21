from typing import Annotated
from urllib.parse import quote

from fastapi import APIRouter, Depends, Request, status
from fastapi.responses import RedirectResponse
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.db import get_session
from app.core.deps import AuthContext, get_auth_context
from app.core.email import EmailSender, get_email_sender
from app.core.exceptions import AppError, InvalidTokenError
from app.core.rate_limit import rate_limiter
from app.models.user import User
from app.schemas.auth import (
    AuthResponse,
    ChangePasswordRequest,
    EmailRequest,
    GoogleAuthorizeResponse,
    GoogleExchangeRequest,
    LoginRequest,
    MagicLinkRequest,
    OtpRequest,
    OtpVerify,
    PasswordResetRequest,
    RegisterRequest,
    RevokeSessionRequest,
    SessionOut,
    SessionResponse,
    StatusResponse,
    TokenRequest,
    UserOut,
)
from app.services import auth as auth_service

router = APIRouter(prefix="/auth", tags=["auth"])


def client_ip(request: Request) -> str:
    return request.client.host if request.client else "unknown"


def client_user_agent(request: Request) -> str | None:
    return request.headers.get("user-agent")


def user_out(user: User) -> UserOut:
    return UserOut.model_validate(user)


@router.post(
    "/register", response_model=AuthResponse, status_code=status.HTTP_201_CREATED
)
async def register(
    body: RegisterRequest,
    request: Request,
    session: Annotated[AsyncSession, Depends(get_session)],
    sender: Annotated[EmailSender, Depends(get_email_sender)],
) -> AuthResponse:
    ip = client_ip(request)
    await rate_limiter.hit(f"register:{ip}:{body.email.lower()}", 10, 3)
    user, token, session_row = await auth_service.register(
        session,
        sender,
        body.email,
        body.password,
        body.name,
        ip,
        client_user_agent(request),
    )
    return AuthResponse(
        token=token,
        expires_at=session_row.expires_at,
        user=user_out(user),
    )


@router.post("/login", response_model=AuthResponse)
async def login(
    body: LoginRequest,
    request: Request,
    session: Annotated[AsyncSession, Depends(get_session)],
) -> AuthResponse:
    ip = client_ip(request)
    await rate_limiter.hit(f"login:{ip}:{body.email.lower()}", 10, 3)
    user, token, session_row = await auth_service.login(
        session,
        body.email,
        body.password,
        ip,
        client_user_agent(request),
    )
    return AuthResponse(
        token=token,
        expires_at=session_row.expires_at,
        user=user_out(user),
    )


@router.post("/logout", status_code=status.HTTP_204_NO_CONTENT)
async def logout(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> None:
    await auth_service.revoke_session(session, auth.session)


@router.post("/logout-all", status_code=status.HTTP_204_NO_CONTENT)
async def logout_all(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> None:
    await auth_service.revoke_all_sessions(session, auth.user.id)


@router.get("/session", response_model=SessionResponse)
async def get_session_info(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
) -> SessionResponse:
    return SessionResponse(
        session=SessionOut.model_validate(auth.session),
        user=user_out(auth.user),
    )


@router.get("/sessions", response_model=list[SessionOut])
async def list_sessions(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> list[SessionOut]:
    rows = await auth_service.list_sessions(session, auth.user.id)
    return [SessionOut.model_validate(row) for row in rows]


@router.post("/sessions/revoke", status_code=status.HTTP_204_NO_CONTENT)
async def revoke_session(
    body: RevokeSessionRequest,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> None:
    await auth_service.revoke_session_by_id(session, auth.user.id, body.session_id)


@router.post(
    "/email-verification/request",
    response_model=StatusResponse,
    status_code=status.HTTP_202_ACCEPTED,
)
async def request_email_verification(
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
    sender: Annotated[EmailSender, Depends(get_email_sender)],
) -> StatusResponse:
    await rate_limiter.hit(f"verify-email-send:{auth.user.id}", 60, 3)
    await auth_service.request_email_verification(session, sender, auth.user)
    return StatusResponse()


@router.post("/email-verification/verify", response_model=UserOut)
async def verify_email(
    body: TokenRequest,
    session: Annotated[AsyncSession, Depends(get_session)],
) -> UserOut:
    user = await auth_service.verify_email(session, body.token)
    return user_out(user)


@router.post(
    "/magic-link/request",
    response_model=StatusResponse,
    status_code=status.HTTP_202_ACCEPTED,
)
async def request_magic_link(
    body: MagicLinkRequest,
    request: Request,
    session: Annotated[AsyncSession, Depends(get_session)],
    sender: Annotated[EmailSender, Depends(get_email_sender)],
) -> StatusResponse:
    ip = client_ip(request)
    await rate_limiter.hit(f"magic-link:{ip}:{body.email.lower()}", 60, 5)
    await auth_service.request_magic_link(session, sender, body.email, body.name)
    return StatusResponse()


@router.post("/magic-link/verify", response_model=AuthResponse)
async def verify_magic_link(
    body: TokenRequest,
    request: Request,
    session: Annotated[AsyncSession, Depends(get_session)],
) -> AuthResponse:
    ip = client_ip(request)
    await rate_limiter.hit(f"magic-link-verify:{ip}", 60, 10)
    user, token, session_row = await auth_service.consume_magic_link(
        session, body.token, ip, client_user_agent(request)
    )
    return AuthResponse(
        token=token,
        expires_at=session_row.expires_at,
        user=user_out(user),
    )


@router.post(
    "/otp/request",
    response_model=StatusResponse,
    status_code=status.HTTP_202_ACCEPTED,
)
async def request_otp(
    body: OtpRequest,
    request: Request,
    session: Annotated[AsyncSession, Depends(get_session)],
    sender: Annotated[EmailSender, Depends(get_email_sender)],
) -> StatusResponse:
    ip = client_ip(request)
    await rate_limiter.hit(f"otp-send:{ip}:{body.email.lower()}", 60, 3)
    await auth_service.request_otp(session, sender, body.email, body.purpose)
    return StatusResponse()


@router.post("/otp/verify", response_model=AuthResponse)
async def verify_otp(
    body: OtpVerify,
    request: Request,
    session: Annotated[AsyncSession, Depends(get_session)],
) -> AuthResponse:
    ip = client_ip(request)
    await rate_limiter.hit(f"otp-verify:{ip}:{body.email.lower()}", 60, 5)
    user, token, session_row = await auth_service.verify_otp(
        session,
        body.email,
        body.code,
        body.purpose,
        ip,
        client_user_agent(request),
    )
    if token is None or session_row is None:
        raise InvalidTokenError("Kode ini tidak menghasilkan sesi")
    return AuthResponse(
        token=token,
        expires_at=session_row.expires_at,
        user=user_out(user),
    )


@router.post(
    "/password/forgot",
    response_model=StatusResponse,
    status_code=status.HTTP_202_ACCEPTED,
)
async def forgot_password(
    body: EmailRequest,
    request: Request,
    session: Annotated[AsyncSession, Depends(get_session)],
    sender: Annotated[EmailSender, Depends(get_email_sender)],
) -> StatusResponse:
    ip = client_ip(request)
    await rate_limiter.hit(f"password-forgot:{ip}:{body.email.lower()}", 60, 3)
    await auth_service.request_password_reset(session, sender, body.email)
    return StatusResponse()


@router.post("/password/reset", response_model=StatusResponse)
async def reset_password(
    body: PasswordResetRequest,
    session: Annotated[AsyncSession, Depends(get_session)],
) -> StatusResponse:
    await auth_service.reset_password(session, body.token, body.new_password)
    return StatusResponse()


@router.post("/password/change", response_model=StatusResponse)
async def change_password(
    body: ChangePasswordRequest,
    auth: Annotated[AuthContext, Depends(get_auth_context)],
    session: Annotated[AsyncSession, Depends(get_session)],
) -> StatusResponse:
    await auth_service.change_password(
        session,
        auth.user,
        auth.session.id,
        body.current_password,
        body.new_password,
        body.revoke_other_sessions,
    )
    return StatusResponse()


@router.post("/google/authorize", response_model=GoogleAuthorizeResponse)
async def google_authorize(
    request: Request,
    session: Annotated[AsyncSession, Depends(get_session)],
) -> GoogleAuthorizeResponse:
    ip = client_ip(request)
    await rate_limiter.hit(f"google-authorize:{ip}", 60, 3)
    url = await auth_service.start_google_oauth(session)
    return GoogleAuthorizeResponse(authorization_url=url)


@router.get("/google/callback")
async def google_callback(
    code: str,
    state: str,
    session: Annotated[AsyncSession, Depends(get_session)],
) -> RedirectResponse:
    settings = get_settings()
    base = f"{settings.mobile_deep_link_base}/google"
    try:
        one_time_code = await auth_service.handle_google_callback(session, code, state)
    except AppError as exc:
        return RedirectResponse(f"{base}?error={quote(exc.code)}")
    return RedirectResponse(f"{base}?code={quote(one_time_code)}")


@router.post("/google/exchange", response_model=AuthResponse)
async def google_exchange(
    body: GoogleExchangeRequest,
    request: Request,
    session: Annotated[AsyncSession, Depends(get_session)],
) -> AuthResponse:
    ip = client_ip(request)
    await rate_limiter.hit(f"google-exchange:{ip}", 60, 10)
    user, token, session_row = await auth_service.exchange_oauth_code(
        session, body.code, ip, client_user_agent(request)
    )
    return AuthResponse(
        token=token,
        expires_at=session_row.expires_at,
        user=user_out(user),
    )
