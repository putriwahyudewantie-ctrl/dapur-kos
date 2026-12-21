from functools import lru_cache
from typing import Literal
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit

from pydantic import Field, field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    database_url: str = Field(description="Connection string PostgreSQL.")
    db_echo: bool = False
    session_expire_days: int = 30
    session_absolute_days: int = 90
    session_update_age_hours: int = 24
    email_verification_expire_minutes: int = 15
    magic_link_expire_minutes: int = 15
    otp_expire_minutes: int = 10
    otp_max_attempts: int = 5
    password_reset_expire_minutes: int = 15
    email_backend: Literal["console", "resend"] = "console"
    resend_api_key: str | None = None
    email_from: str = "Dapur Kos <noreply@dapurkos.local>"
    mobile_deep_link_base: str = "dapurkos://auth"
    google_client_id: str | None = None
    google_client_secret: str | None = None
    google_redirect_uri: str | None = None

    @field_validator("database_url")
    @classmethod
    def normalize_database_url(cls, value: str) -> str:
        if value.startswith("postgres://"):
            value = "postgresql+asyncpg://" + value.removeprefix("postgres://")
        elif value.startswith("postgresql://"):
            value = "postgresql+asyncpg://" + value.removeprefix("postgresql://")

        parts = urlsplit(value)
        params: list[tuple[str, str]] = []
        for key, param_value in parse_qsl(parts.query, keep_blank_values=True):
            if key == "sslmode":
                params.append(("ssl", param_value))
            elif key not in {"channel_binding", "gssencmode", "options"}:
                params.append((key, param_value))
        return urlunsplit(parts._replace(query=urlencode(params)))


@lru_cache
def get_settings() -> Settings:
    return Settings()
