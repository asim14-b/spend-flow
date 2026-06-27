# SpendFlow API (FastAPI)

REST backend for SpendFlow — personal expense tracker (PKR). Async SQLAlchemy,
argon2 PIN auth with JWT + account lockout, dashboard/history aggregation, and a
pluggable email sender that logs PINs to the console in dev.

## Stack
- **FastAPI** + Uvicorn, **Pydantic v2** (`pydantic-settings` for config)
- **SQLAlchemy 2.0 async** + **Alembic** — SQLite (`aiosqlite`) by default, Postgres (`asyncpg`) for prod
- **argon2-cffi** PIN hashing, **PyJWT** access/refresh tokens
- **pytest** + httpx async client

## Quick start (SQLite, zero setup)

```bash
cd backend
python -m venv .venv && source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env            # defaults are fine for dev
uvicorn app.main:app --reload
```

Open the interactive docs at **http://127.0.0.1:8000/docs**.

On startup (in `dev`/`test`) the app creates tables and seeds the default
categories. In `dev`, signup **logs the 6-digit PIN to the console** (look for the
`SpendFlow PIN (console email)` banner) so you can log in with zero email setup.

## Tests

```bash
cd backend
ENVIRONMENT=test python -m pytest -q
```

15 tests cover signup/login, wrong-PIN + **account lockout**, refresh, change-PIN,
expense CRUD + ownership scoping, custom categories, history search, and the
dashboard totals/budget-state/donut.

## Production-grade run (Postgres + Alembic)

```bash
docker compose up -d db          # from repo root
cd backend
export DATABASE_URL=postgresql+asyncpg://spendflow:spendflow@localhost:5432/spendflow
export ENVIRONMENT=prod
alembic upgrade head             # apply migrations (prod doesn't auto-create tables)
uvicorn app.main:app
```

## API surface (`/api/v1`)

| Method | Path | Auth | Purpose |
|---|---|---|---|
| POST | `/auth/signup` | – | Create user → generate + email PIN |
| POST | `/auth/login` | – | email + PIN → access + refresh JWT (lockout after 5 fails) |
| POST | `/auth/refresh` | – | refresh token → new access token |
| POST | `/auth/forgot-pin` | – | email a fresh PIN |
| POST | `/auth/change-pin` | ✓ | verify current → set new PIN |
| GET/POST | `/categories` | ✓ | list defaults + custom / create custom |
| POST | `/expenses` | ✓ | create expense |
| GET/PATCH/DELETE | `/expenses/{id}` | ✓ | fetch / update / delete (owner-scoped) |
| GET | `/expenses` | ✓ | history list — `q`, `category_id`, `date_from`, `date_to`, `limit`, `offset` |
| GET | `/history/monthly` | ✓ | monthly trend series + change % |
| GET | `/dashboard` | ✓ | month total, donut, budget status, recent |
| GET/PATCH | `/me` | ✓ | profile, monthly threshold, currency |

Auth is `Authorization: Bearer <access_token>`.

## Notes for the Flutter client
- Money is always returned as a 2-decimal string (`"1250.00"`); parse with `Decimal`/`double` and format via `intl` as `Rs 1,250`.
- Category `color` is a **design-system token name** (e.g. `--cat-food`) — map it to the Flutter theme's category palette.
- Budget `state` is one of `healthy` | `caution` | `over` | `no_budget`, matching the design system's `BudgetProgress`/`AlertBanner` tones.
- `dashboard.budget.percent_used` is a whole number; show the caution banner at `caution`, the over-budget alert at `over`.

## Layout

```
backend/
  app/
    main.py                 # app factory + lifespan (create tables/seed in dev)
    core/                   # config, security (argon2/JWT), deps (current user)
    db/                     # async session, declarative base, category seed
    models/                 # User, Category, Expense
    schemas/                # Pydantic v2 request/response models
    api/v1/                 # auth, expenses, categories, dashboard, history, settings
    services/               # email (console/resend/smtp), stats (dashboard/trend)
  alembic/                  # async migration env + initial migration
  tests/                    # pytest suite
  requirements.txt, .env.example, pytest.ini, alembic.ini
```
