"""Auth endpoints: signup, login (with account lockout), refresh, forgot/change PIN."""
from __future__ import annotations

from datetime import datetime, timedelta, timezone

import jwt
from fastapi import APIRouter, HTTPException, status
from sqlalchemy import select

from app.core.config import settings
from app.core.deps import CurrentUser, DbSession
from app.core.security import (
    create_access_token,
    create_refresh_token,
    decode_token,
    generate_pin,
    hash_pin,
    needs_rehash,
    verify_pin,
)
from app.models import User
from app.schemas.auth import (
    ChangePinRequest,
    ForgotPinRequest,
    LoginRequest,
    RefreshRequest,
    SignupRequest,
)
from app.schemas.common import AccessToken, Message, TokenPair
from app.services.email import send_pin_email

router = APIRouter(prefix="/auth", tags=["auth"])


async def _get_user_by_email(db: DbSession, email: str) -> User | None:
    return (
        await db.execute(select(User).where(User.email == email.lower()))
    ).scalar_one_or_none()


@router.post("/signup", response_model=Message, status_code=status.HTTP_201_CREATED)
async def signup(payload: SignupRequest, db: DbSession) -> Message:
    email = payload.email.lower()
    if await _get_user_by_email(db, email):
        # Don't reveal which emails exist — generic conflict.
        raise HTTPException(status.HTTP_409_CONFLICT, "Could not create account.")

    pin = generate_pin()
    user = User(
        full_name=payload.full_name.strip(),
        email=email,
        mobile=payload.mobile,
        pin_hash=hash_pin(pin),
        currency=settings.default_currency,
    )
    db.add(user)
    await db.flush()

    await send_pin_email(to_email=email, full_name=user.full_name, pin=pin)
    return Message(message="Account created. Your 6-digit PIN has been emailed to you.")


@router.post("/login", response_model=TokenPair)
async def login(payload: LoginRequest, db: DbSession) -> TokenPair:
    generic = HTTPException(status.HTTP_401_UNAUTHORIZED, "Incorrect email or PIN.")
    user = await _get_user_by_email(db, payload.email)
    if user is None:
        raise generic

    now = datetime.now(timezone.utc)
    locked_until = user.locked_until
    if locked_until is not None:
        # SQLite returns naive datetimes; treat stored times as UTC.
        if locked_until.tzinfo is None:
            locked_until = locked_until.replace(tzinfo=timezone.utc)
        if locked_until > now:
            mins = max(1, int((locked_until - now).total_seconds() // 60) + 1)
            raise HTTPException(
                status.HTTP_429_TOO_MANY_REQUESTS,
                f"Account locked. Try again in about {mins} minute(s).",
            )

    if not verify_pin(payload.pin, user.pin_hash):
        user.failed_login_attempts += 1
        if user.failed_login_attempts >= settings.max_failed_logins:
            user.locked_until = now + timedelta(minutes=settings.lockout_minutes)
            user.failed_login_attempts = 0
        # Persist the counter/lockout NOW — otherwise raising propagates through
        # get_db's rollback and the increment is lost, so lockout never engages.
        await db.commit()
        raise generic

    # Success — reset counters, opportunistically upgrade the hash.
    user.failed_login_attempts = 0
    user.locked_until = None
    if needs_rehash(user.pin_hash):
        user.pin_hash = hash_pin(payload.pin)

    return TokenPair(
        access_token=create_access_token(user.id),
        refresh_token=create_refresh_token(user.id),
    )


@router.post("/refresh", response_model=AccessToken)
async def refresh(payload: RefreshRequest, db: DbSession) -> AccessToken:
    try:
        claims = decode_token(payload.refresh_token, expected_type="refresh")
        user_id = int(claims["sub"])
    except (jwt.PyJWTError, KeyError, ValueError):
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Invalid refresh token.")

    user = await db.get(User, user_id)
    if user is None:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Invalid refresh token.")
    return AccessToken(access_token=create_access_token(user.id))


@router.post("/forgot-pin", response_model=Message)
async def forgot_pin(payload: ForgotPinRequest, db: DbSession) -> Message:
    user = await _get_user_by_email(db, payload.email)
    # Always return the same message so we don't leak which emails are registered.
    if user is not None:
        pin = generate_pin()
        user.pin_hash = hash_pin(pin)
        user.failed_login_attempts = 0
        user.locked_until = None
        await db.flush()
        await send_pin_email(to_email=user.email, full_name=user.full_name, pin=pin)
    return Message(message="If that email is registered, a fresh PIN is on its way.")


@router.post("/change-pin", response_model=Message)
async def change_pin(payload: ChangePinRequest, user: CurrentUser, db: DbSession) -> Message:
    if not verify_pin(payload.current_pin, user.pin_hash):
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "Current PIN is incorrect.")
    if not payload.new_pin.isdigit() or len(payload.new_pin) != settings.pin_length:
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_ENTITY, "PIN must be 6 digits.")
    user.pin_hash = hash_pin(payload.new_pin)
    return Message(message="PIN updated.")
