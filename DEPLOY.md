# SpendFlow — Docker, Supabase & Deploy

This covers three things:

1. **Run the whole stack locally with Docker** (Postgres + API + web).
2. **Provision the database on Supabase** (managed Postgres).
3. **Deploy to Render** (API + web) via the `render.yaml` blueprint.

The same containers run locally and in production — only `DATABASE_URL` and a
couple of env vars change.

---

## 1. Run locally with Docker

Requires Docker Desktop.

```bash
docker compose up --build
```

That starts three services:

| Service | URL | Notes |
|---|---|---|
| `web` | http://localhost:3000 | Next.js app |
| `api` | http://localhost:8000/docs | FastAPI + Swagger |
| `db`  | localhost:5432 | Postgres 16 (volume-backed) |

The API runs `ENVIRONMENT=prod` and applies Alembic migrations on boot, exactly
like production. In dev, signup **logs the 6-digit PIN to the console** — watch
for it:

```bash
docker compose logs -f api      # sign up on the web app, copy the PIN, log in
```

Stop with `docker compose down` (add `-v` to also wipe the database volume).

To use your own JWT secret locally, copy `.env.example` → `.env` and set it.

---

## 2. Provision Supabase (managed Postgres)

1. Create a project at <https://supabase.com> → **New project**. Pick a region
   and a database password (save it).
2. Project → **Connect** (top bar) → **ORMs / Connection string**. You want the
   **Transaction pooler** (port `6543`) URI — it looks like:

   ```
   postgresql://postgres.<ref>:<password>@aws-0-<region>.pooler.supabase.com:6543/postgres
   ```

3. Convert it to the async driver SpendFlow uses by swapping the scheme to
   `postgresql+asyncpg://`:

   ```
   postgresql+asyncpg://postgres.<ref>:<password>@aws-0-<region>.pooler.supabase.com:6543/postgres
   ```

   That is your `DATABASE_URL`.

**Why the pooler works:** Supabase's transaction pooler (PgBouncer) doesn't
support cached prepared statements. The app auto-detects `pooler.supabase.com`
in the URL and disables asyncpg's statement cache, so the **same URL works for
both the app and migrations** — no extra config. (For any other PgBouncer host,
set `DB_DISABLE_PREPARED_STATEMENTS=true`.)

> Test it against the local containers first, pointed at Supabase:
> ```bash
> DATABASE_URL='postgresql+asyncpg://postgres.<ref>:<pw>@aws-0-<region>.pooler.supabase.com:6543/postgres' \
>   docker compose run --rm -e DATABASE_URL api alembic upgrade head
> ```
> If that prints the migration and exits 0, your URL is correct.

---

## 3. Deploy to Render (API + web)

The `render.yaml` blueprint defines both services.

1. **Push to GitHub.** This folder isn't a git repo yet:

   ```bash
   git init && git add -A && git commit -m "SpendFlow: docker + supabase + render"
   git branch -M main
   git remote add origin https://github.com/<you>/spendflow.git
   git push -u origin main
   ```

2. **Create the blueprint.** Render Dashboard → **New** → **Blueprint** →
   select the repo. Render reads `render.yaml` and proposes two services:
   `spendflow-api` (Docker) and `spendflow-web` (Node). Apply.

3. **Set the secret env vars** (the `sync: false` ones). On the **first** apply
   Render will prompt for them; you can also set them later under each service →
   **Environment**:

   | Service | Key | Value |
   |---|---|---|
   | spendflow-api | `DATABASE_URL` | your Supabase `postgresql+asyncpg://...:6543/postgres` URL |
   | spendflow-api | `CORS_ORIGINS` | `https://spendflow-web.onrender.com` (your web URL) |
   | spendflow-web | `NEXT_PUBLIC_API_BASE_URL` | `https://spendflow-api.onrender.com/api/v1` (your API URL) |

   `JWT_SECRET` is generated automatically.

   > The two URLs reference each other, so do one pass to learn the real
   > hostnames Render assigns, fill these three values, then **Manual Deploy →
   > Clear build cache & deploy** on both services. `NEXT_PUBLIC_API_BASE_URL`
   > is baked into the web bundle at build time, so the web service must rebuild
   > after you set it.

4. **Verify.**

   ```bash
   curl https://spendflow-api.onrender.com/health      # {"status":"ok",...}
   ```

   Open the web URL, sign up, and read the PIN. In production you'll want real
   email delivery — set `EMAIL_MODE=resend` + `RESEND_API_KEY` (or `smtp` + the
   `SMTP_*` vars) on `spendflow-api` instead of the console default.

### Notes
- **Free tier** spins services down when idle; the first request after a cold
  start takes ~30s. The API health check keeps Render aware of readiness.
- **Migrations** run automatically on every API boot (`entrypoint.sh` →
  `alembic upgrade head`), so deploys stay in sync with the schema.
- The **Flutter app** (`app/`) isn't deployed here; point it at the API URL via
  its own config and build with your Dart SDK.
