from datetime import datetime
from typing import Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, EmailStr, Field

OtpPurpose = Literal["sign-in", "email-verification"]


class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    name: str | None = Field(default=None, max_length=120)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    email: EmailStr
    name: str | None
    email_verified: bool
    created_at: datetime


class SessionOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    created_at: datetime
    expires_at: datetime
    ip_address: str | None
    user_agent: str | None


class AuthResponse(BaseModel):
    token: str
    expires_at: datetime
    user: UserOut


class SessionResponse(BaseModel):
    session: SessionOut
    user: UserOut


class TokenRequest(BaseModel):
    token: str = Field(min_length=1, max_length=512)


class EmailRequest(BaseModel):
    email: EmailStr


class MagicLinkRequest(EmailRequest):
    name: str | None = Field(default=None, max_length=120)


class OtpRequest(EmailRequest):
    purpose: OtpPurpose = "sign-in"


class OtpVerify(EmailRequest):
    code: str = Field(min_length=6, max_length=6, pattern=r"^\d{6}$")
    purpose: OtpPurpose = "sign-in"


class PasswordResetRequest(BaseModel):
    token: str = Field(min_length=1, max_length=512)
    new_password: str = Field(min_length=8, max_length=128)


class ChangePasswordRequest(BaseModel):
    current_password: str = Field(min_length=1, max_length=128)
    new_password: str = Field(min_length=8, max_length=128)
    revoke_other_sessions: bool = True


class RevokeSessionRequest(BaseModel):
    session_id: UUID


class GoogleAuthorizeResponse(BaseModel):
    authorization_url: str


class GoogleExchangeRequest(BaseModel):
    code: str = Field(min_length=1, max_length=512)


class StatusResponse(BaseModel):
    status: bool = True
