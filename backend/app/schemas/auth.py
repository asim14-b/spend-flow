from __future__ import annotations

from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict, EmailStr, Field


class SignupRequest(BaseModel):
    full_name: str = Field(min_length=1, max_length=120)
    email: EmailStr
    mobile: str | None = Field(default=None, max_length=32)


class LoginRequest(BaseModel):
    email: EmailStr
    pin: str = Field(min_length=4, max_length=12)


class RefreshRequest(BaseModel):
    refresh_token: str


class ForgotPinRequest(BaseModel):
    email: EmailStr


class ChangePinRequest(BaseModel):
    current_pin: str = Field(min_length=4, max_length=12)
    new_pin: str = Field(min_length=6, max_length=6)


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    full_name: str
    email: EmailStr
    mobile: str | None
    monthly_threshold: Decimal | None
    currency: str
    created_at: datetime


class UserUpdate(BaseModel):
    full_name: str | None = Field(default=None, min_length=1, max_length=120)
    mobile: str | None = Field(default=None, max_length=32)
    monthly_threshold: Decimal | None = Field(default=None, ge=0)
    currency: str | None = Field(default=None, min_length=2, max_length=8)
