import logging
from pathlib import Path
from typing import Protocol

import httpx
from jinja2 import Environment, FileSystemLoader, select_autoescape
from app.core.config import get_settings

logger = logging.getLogger(__name__)

_TEMPLATES_DIR = Path(__file__).resolve().parent.parent / "templates" / "email"

_template_env = Environment(
    loader=FileSystemLoader(_TEMPLATES_DIR),
    autoescape=select_autoescape(["html"]),
)


def render_email(template_name: str, **context: object) -> str:
    return _template_env.get_template(template_name).render(**context)


class EmailSender(Protocol):
    async def send(
        self, to: str, subject: str, text: str, html: str | None = None
    ) -> None: ...


class ConsoleEmailSender:
    async def send(
        self, to: str, subject: str, text: str, html: str | None = None
    ) -> None:
        logger.info("email to=%s subject=%s\n%s", to, subject, text)


class ResendEmailSender:
    def __init__(self, api_key: str, sender: str) -> None:
        self._api_key = api_key
        self._sender = sender

    async def send(
        self, to: str, subject: str, text: str, html: str | None = None
    ) -> None:
        payload: dict[str, object] = {
            "from": self._sender,
            "to": [to],
            "subject": subject,
            "text": text,
        }
        if html is not None:
            payload["html"] = html
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.post(
                "https://api.resend.com/emails",
                headers={"Authorization": f"Bearer {self._api_key}"},
                json=payload,
            )
            response.raise_for_status()


def get_email_sender() -> EmailSender:
    settings = get_settings()
    if settings.email_backend == "resend":
        if not settings.resend_api_key:
            raise RuntimeError("RESEND_API_KEY belum diisi")
        return ResendEmailSender(settings.resend_api_key, settings.email_from)
    return ConsoleEmailSender()
