"""RogueSpyder Cloud AI application entry point.

FastAPI provides the HTTP interface independently of the underlying
AI provider. Microsoft Foundry integration will be introduced later
using Azure identity rather than embedded API credentials.
"""

import os
from pathlib import Path

from fastapi import FastAPI, HTTPException
from fastapi.responses import HTMLResponse
from pydantic import BaseModel, Field


APP_VERSION = "0.1.0"
APP_NAME = "RogueSpyder Cloud AI"

app = FastAPI(
    title=APP_NAME,
    version=APP_VERSION,
    description="Azure-native AI platform engineering demonstration.",
)


class ChatRequest(BaseModel):
    """Validate incoming chat requests before provider invocation."""

    message: str = Field(min_length=1, max_length=4000)


@app.get("/", response_class=HTMLResponse)
def index():
    """Serve the browser interface without a separate frontend build."""

    return Path(__file__).with_name("index.html").read_text(
        encoding="utf-8"
    )


@app.get("/healthz")
def health():
    """Liveness endpoint used by Kubernetes."""

    return {"status": "healthy"}


@app.get("/readyz")
def readiness():
    """Application readiness, independent of optional AI integration."""

    return {"status": "ready"}


@app.get("/api/info")
def information():
    """Expose non-sensitive application and runtime information."""

    return {
        "application": APP_NAME,
        "version": APP_VERSION,
        "environment": os.getenv("APP_ENVIRONMENT", "development"),
        "platform": os.getenv("APP_PLATFORM", "local"),
        "hostname": os.getenv("HOSTNAME", "localhost"),
        "ai_provider": "Microsoft Foundry",
        "ai_status": "not_configured",
    }


@app.post("/api/chat")
def chat(request: ChatRequest):
    """Reserve the API contract for future Foundry integration."""

    raise HTTPException(
        status_code=503,
        detail="Microsoft Foundry integration is not configured yet.",
    )
