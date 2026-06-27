# SpendFlow

Personal expense tracker (PKR) — a **FastAPI** backend with two clients: a
**Flutter** mobile app and a responsive **Next.js** web app. Replaces a manual
monthly Google Sheet with fast expense entry, a visual dashboard (donut + budget
threshold), searchable history, and in-app budget warnings.

```
Spendflow/
  backend/            # FastAPI REST API      ✅ implemented + tested (15 passing)
  app/                # Flutter app           ✅ implemented (written, compile on your SDK)
  web/                # Next.js web app        ✅ implemented + build-verified
  docker-compose.yml  # Postgres for production-grade local runs
  README.md
```

## Status

- **Backend** — complete and verified. Async SQLAlchemy, argon2 PIN + JWT auth with
  account lockout, dashboard/history aggregation, console-email PIN delivery for dev,
  Alembic migrations, 15 passing tests. See [`backend/README.md`](backend/README.md).
- **Flutter app** — feature-complete for the core flow (auth, dashboard, add expense,
  history, settings), wired to this API with Riverpod + go_router + dio + fl_chart.
  Written but not compiled here (no Dart SDK in the build sandbox); run
  `flutter create .` then `flutter pub get` to generate platform folders. See
  [`app/README.md`](app/README.md).
- **Web app** — complete and build-verified (`next build` passes, all routes
  prerender, types check clean). Responsive desktop (sidebar + multi-column) and
  mobile (bottom nav + FAB) from one design system. See [`web/README.md`](web/README.md).

## Run the backend in 30 seconds

```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
# open http://127.0.0.1:8000/docs ; sign up, then read the PIN from the console log
```

## Run the web app

```bash
cd web
npm install
cp .env.local.example .env.local     # points at http://localhost:8000/api/v1 by default
npm run dev                          # http://localhost:3000
```

The backend must be running first. In dev, sign up on the web app and read the
6-digit PIN from the backend console to log in. Resize the browser to see the
layout switch between the desktop sidebar and the mobile bottom-nav.

## Design system

All three implementations share one visual direction (purple→blue gradient, large
radii, Poppins/Inter, `Rs 48,200` formatting, category palette). The backend speaks
its language too: category colors are stored as token names (`--cat-food`) and budget
states match the design system's `BudgetProgress` / `AlertBanner` tones. The web app
ports the tokens 1:1 as CSS variables (`web/src/app/globals.css`) and maps them to
Tailwind utilities; charts are hand-built (SVG donut, CSS trend bars) so there's no
chart-library dependency.
