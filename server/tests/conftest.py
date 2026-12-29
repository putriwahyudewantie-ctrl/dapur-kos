import pytest_asyncio
from httpx import ASGITransport, AsyncClient
from sqlalchemy import delete
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine
from sqlalchemy.pool import NullPool

from app.core.config import get_settings
from app.core.db import get_session
from app.core.email import get_email_sender
from app.core.rate_limit import rate_limiter
from app.main import app
from app.models.recipe import RecipeFavorite


class CapturingEmailSender:
    def __init__(self) -> None:
        self.sent: list[dict[str, str | None]] = []

    async def send(
        self, to: str, subject: str, text: str, html: str | None = None
    ) -> None:
        self.sent.append({"to": to, "subject": subject, "text": text, "html": html})


@pytest_asyncio.fixture
async def db_session():
    settings = get_settings()
    engine = create_async_engine(
        settings.database_url,
        poolclass=NullPool,
        connect_args={"statement_cache_size": 0},
    )
    async with engine.connect() as connection:
        transaction = await connection.begin()
        session = AsyncSession(
            bind=connection,
            join_transaction_mode="create_savepoint",
            expire_on_commit=False,
        )
        try:
            yield session
        finally:
            await session.close()
            await transaction.rollback()
    await engine.dispose()


@pytest_asyncio.fixture
async def sender() -> CapturingEmailSender:
    return CapturingEmailSender()


@pytest_asyncio.fixture
async def client(db_session, sender):
    await db_session.execute(delete(RecipeFavorite))
    await db_session.flush()

    async def override_session():
        yield db_session

    app.dependency_overrides[get_session] = override_session
    app.dependency_overrides[get_email_sender] = lambda: sender
    rate_limiter.clear()
    async with AsyncClient(
        transport=ASGITransport(app=app), base_url="http://test"
    ) as http_client:
        yield http_client
    app.dependency_overrides.clear()
    rate_limiter.clear()
