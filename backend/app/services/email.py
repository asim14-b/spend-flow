"""Pluggable PIN email sender.

`console` mode logs the PIN to stdout so the whole auth flow is testable with
zero email setup — exactly what the build plan calls for in dev. `resend` and
`smtp` modes do real delivery when configured.
"""
from __future__ import annotations

import logging

from app.core.config import settings

logger = logging.getLogger("spendflow.email")


def _render_pin_email(full_name: str, pin: str) -> tuple[str, str]:
    subject = "Your SpendFlow PIN"
    body = (
        f"Hi {full_name},\n\n"
        f"Your 6-digit SpendFlow PIN is: {pin}\n\n"
        f"Use your email and this PIN to log in. You can change it anytime in "
        f"Settings, or request a new one from the login screen.\n\n"
        f"— SpendFlow"
    )
    return subject, body


async def send_pin_email(*, to_email: str, full_name: str, pin: str) -> None:
    subject, body = _render_pin_email(full_name, pin)

    if settings.email_mode == "console":
        # Loud, greppable banner so the PIN is easy to spot in dev logs.
        logger.warning(
            "\n========== SpendFlow PIN (console email) ==========\n"
            "To:      %s\n"
            "Subject: %s\n"
            "PIN:     %s\n"
            "===================================================",
            to_email,
            subject,
            pin,
        )
        return

    if settings.email_mode == "resend":
        await _send_via_resend(to_email, subject, body)
        return

    if settings.email_mode == "smtp":
        _send_via_smtp(to_email, subject, body)
        return

    raise RuntimeError(f"Unknown email_mode: {settings.email_mode}")


async def _send_via_resend(to_email: str, subject: str, body: str) -> None:
    if not settings.resend_api_key:
        raise RuntimeError("email_mode=resend but RESEND_API_KEY is not set")
    import httpx

    async with httpx.AsyncClient(timeout=10) as client:
        resp = await client.post(
            "https://api.resend.com/emails",
            headers={"Authorization": f"Bearer {settings.resend_api_key}"},
            json={
                "from": settings.email_from,
                "to": [to_email],
                "subject": subject,
                "text": body,
            },
        )
        resp.raise_for_status()


def _send_via_smtp(to_email: str, subject: str, body: str) -> None:
    if not settings.smtp_host:
        raise RuntimeError("email_mode=smtp but SMTP_HOST is not set")
    import smtplib
    from email.message import EmailMessage

    msg = EmailMessage()
    msg["From"] = settings.email_from
    msg["To"] = to_email
    msg["Subject"] = subject
    msg.set_content(body)

    with smtplib.SMTP(settings.smtp_host, settings.smtp_port) as server:
        server.starttls()
        if settings.smtp_user and settings.smtp_password:
            server.login(settings.smtp_user, settings.smtp_password)
        server.send_message(msg)
