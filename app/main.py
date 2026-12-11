"""A small API used to demonstrate the deployment pipeline."""
import os
import platform
from datetime import datetime, timezone

from fastapi import FastAPI

app = FastAPI(title="demo-api", version=os.getenv("APP_VERSION", "dev"))

STARTED_AT = datetime.now(timezone.utc)


@app.get("/")
def root() -> dict:
    return {
        "service": "demo-api",
        "environment": os.getenv("APP_ENV", "local"),
        "version": os.getenv("APP_VERSION", "dev"),
    }


@app.get("/healthz")
def healthz() -> dict:
    """Liveness probe: the process is up."""
    return {"status": "ok"}


@app.get("/readyz")
def readyz() -> dict:
    """Readiness probe: the app can serve traffic."""
    uptime = (datetime.now(timezone.utc) - STARTED_AT).total_seconds()
    return {"status": "ready", "uptime_seconds": round(uptime, 1), "host": platform.node()}
