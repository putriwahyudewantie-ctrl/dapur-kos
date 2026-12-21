import asyncio
import time
from dataclasses import dataclass

from app.core.exceptions import TooManyAttemptsError


@dataclass
class _Entry:
    count: int
    expires_at: float


class RateLimiter:
    def __init__(self, max_entries: int = 100_000) -> None:
        self._entries: dict[str, _Entry] = {}
        self._lock = asyncio.Lock()
        self._max_entries = max_entries

    async def hit(self, key: str, window: int, maximum: int) -> None:
        async with self._lock:
            now = time.monotonic()
            entry = self._entries.get(key)
            if entry is None or now >= entry.expires_at:
                entry = _Entry(count=0, expires_at=now + window)
            entry.count += 1
            self._entries[key] = entry
            if len(self._entries) > self._max_entries:
                self._prune(now)
            if entry.count > maximum:
                retry_after = max(1, int(entry.expires_at - now) + 1)
                raise TooManyAttemptsError(details={"retry_after": retry_after})

    def _prune(self, now: float) -> None:
        expired = [
            key for key, entry in self._entries.items() if now >= entry.expires_at
        ]
        for key in expired:
            del self._entries[key]

    def clear(self) -> None:
        self._entries.clear()


rate_limiter = RateLimiter()
