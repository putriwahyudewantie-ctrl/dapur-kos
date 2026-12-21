import logging
from typing import Protocol

import httpx

from app.core.config import get_settings

logger = logging.getLogger(__name__)


class EmailSender(Protocol):
    async def send(self, to: str, subject: str, text: str) -> None: ...


class ConsoleEmailSender:
    async def send(self, to: str, subject: str, text: str) -> None:
        logger.info("email to=%s subject=%s\n%s", to, subject, text)


class ResendEmailSender:
    def __init__(self, api_key: str, sender: str) -> None:
        self._api_key = api_key
        self._sender = sender

    async def send(self, to: str, subject: str, text: str) -> None:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.post(
                "https://api.resend.com/emails",
                headers={"Authorization": f"Bearer {self._api_key}"},
                json={
                    "from": self._sender,
                    "to": [to],
                    "subject": subject,
                    "text": text,
                },
            )
            response.raise_for_status()


def get_email_sender() -> EmailSender:
    settings = get_settings()
    if settings.email_backend == "resend":
        if not settings.resend_api_key:
            raise RuntimeError("RESEND_API_KEY belum diisi")
        return ResendEmailSender(settings.resend_api_key, settings.email_from)
    return ConsoleEmailSender()
