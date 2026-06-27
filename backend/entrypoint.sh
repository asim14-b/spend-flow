#!/usr/bin/env sh
# Apply schema migrations, then start the API. Works against local Postgres,
# Supabase, or any Postgres reachable via DATABASE_URL.
set -e

echo "[entrypoint] Running database migrations (alembic upgrade head)..."
alembic upgrade head

echo "[entrypoint] Starting Uvicorn on port ${PORT:-8000}..."
exec uvicorn app.main:app --host 0.0.0.0 --port "${PORT:-8000}"
