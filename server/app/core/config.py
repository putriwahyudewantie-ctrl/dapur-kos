from functools import lru_cache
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
    jwt_secret: str = Field(description="Rahasia tanda tangan token JWT.")
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 60 * 24 * 7
    db_echo: bool = False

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
