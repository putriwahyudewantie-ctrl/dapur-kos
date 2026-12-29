from collections.abc import Awaitable, Callable
from typing import TypeVar

from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

T = TypeVar("T")


async def run_once(
    session: AsyncSession,
    client_request_id: str | None,
    lookup: Callable[[], Awaitable[T | None]] | None,
    apply: Callable[[], Awaitable[T]],
) -> T:
    if client_request_id is None or lookup is None:
        return await apply()
    existing = await lookup()
    if existing is not None:
        return existing
    try:
        async with session.begin_nested():
            return await apply()
    except IntegrityError:
        existing = await lookup()
        if existing is None:
            raise
        return existing
