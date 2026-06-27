"""SpendFlow API entrypoint."""
from __future__ import annotations

import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.router import api_router
from app.core.config import settings
from app.db.base import Base, import_all_models
from app.db.seed import seed_default_categories
from app.db.session import AsyncSessionLocal, engine

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s | %(message)s")
logger = logging.getLogger("spendflow")


@asynccontextmanager
async def lifespan(app: FastAPI):
    import_all_models()
    # For instant local dev/tests we create tables directly. In production,
    # Alembic migrations own the schema (see backend/alembic/).
    if settings.environment in ("dev", "test"):
        async with engine.begin() as conn:
            await conn.run_sync(Base.metadata.create_all)
    async with AsyncSessionLocal() as db:
        created = await seed_default_categories(db)
        await db.commit()
        if created:
            logger.info("Seeded %d default categories.", created)
    yield
    await engine.dispose()


def create_app() -> FastAPI:
    app = FastAPI(
        title=settings.app_name,
        version="1.0.0",
        lifespan=lifespan,
        description="SpendFlow — personal expense tracker API (FastAPI).",
    )

    # The web + Flutter clients talk to this API. Origins come from CORS_ORIGINS
    # ("*" in dev; set explicit origins in prod, e.g. the deployed web URL).
    cors_origins = [o.strip() for o in settings.cors_origins.split(",") if o.strip()]
    app.add_middleware(
        CORSMiddleware,
        allow_origins=cors_origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @app.get("/health", tags=["meta"])
    async def health() -> dict[str, str]:
        return {"status": "ok", "service": settings.app_name}

    app.include_router(api_router, prefix=settings.api_v1_prefix)
    return app


app = create_app()
