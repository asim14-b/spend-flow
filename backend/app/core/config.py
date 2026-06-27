"""Application configuration, loaded from environment / .env via pydantic-settings."""
from __future__ import annotations

from functools import lru_cache
from typing import Literal

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    # --- App ---
    app_name: str = "SpendFlow API"
    api_v1_prefix: str = "/api/v1"
    environment: Literal["dev", "prod", "test"] = "dev"

    # --- Database ---
    # Default: instant local dev / tests on SQLite. Point at Postgres for prod:
    #   postgresql+asyncpg://user:pass@localhost:5432/spendflow
    database_url: str = "sqlite+aiosqlite:///./spendflow.db"
    # Supabase / PgBouncer transaction pooler can't cache prepared statements.
    # Auto-enabled for *.pooler.supabase.com URLs; force it on for any other
    # pooler by setting DB_DISABLE_PREPARED_STATEMENTS=true.
    db_disable_prepared_statements: bool = False
    # Force TLS for Postgres (auto-enabled for *.supabase.* hosts).
    db_require_ssl: bool = False

    # --- Auth / JWT ---
    jwt_secret: str = Field(default="change-me-in-prod-please-32+chars-long")
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 30
    refresh_token_expire_days: int = 30

    # --- PIN / lockout ---
    pin_length: int = 6
    max_failed_logins: int = 5
    lockout_minutes: int = 15

    # --- Email ---
    # console: log the PIN to stdout (no setup, perfect for dev).
    # resend / smtp: real delivery (configure the matching fields below).
    email_mode: Literal["console", "resend", "smtp"] = "console"
    email_from: str = "SpendFlow <no-reply@spendflow.app>"
    resend_api_key: str | None = None
    smtp_host: str | None = None
    smtp_port: int = 587
    smtp_user: str | None = None
    smtp_password: str | None = None

    # --- CORS ---
    # Comma-separated list of allowed web origins, or "*" for all (dev default).
    # In prod set e.g. CORS_ORIGINS=https://spendflow-web.onrender.com
    cors_origins: str = "*"

    # --- Defaults ---
    default_currency: str = "PKR"


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
