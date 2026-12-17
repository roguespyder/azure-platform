"""RogueSpyder Cloud AI application entry point."""

import os
from functools import lru_cache
from pathlib import Path
from urllib.parse import urlparse

from fastapi import FastAPI, HTTPException
from fastapi.responses import HTMLResponse
from openai import APIConnectionError, APITimeoutError, OpenAI, RateLimitError, APIStatusError
from pydantic import BaseModel, Field


APP_VERSION = "0.1.0"
APP_NAME = "RogueSpyder Cloud AI"

app = FastAPI(
    title=APP_NAME,
    version=APP_VERSION,
    description="Azure-native AI platform engineering demonstration.",
)
REQUEST_TIMEOUT_SECONDS = 20.0


def ai_configuration():
    endpoint = os.getenv("AZURE_OPENAI_ENDPOINT", "").strip()
    deployment = os.getenv("AZURE_OPENAI_DEPLOYMENT", "").strip()
    return endpoint, deployment


@lru_cache(maxsize=1)
def _azure_client():
    """Create and reuse the Azure client only when inference is requested."""
    from azure.identity import WorkloadIdentityCredential, get_bearer_token_provider

    credential = WorkloadIdentityCredential()
    token_provider = get_bearer_token_provider(
        credential, "https://cognitiveservices.azure.com/.default"
    )
    endpoint, _ = ai_configuration()
    base_url = f"{endpoint.rstrip('/')}/openai/v1/"
    return OpenAI(
        base_url=base_url,
        # The v1 API uses standard Bearer authentication; this callable
        # supplies a short-lived Entra token, never an API key.
        api_key=token_provider,
        timeout=REQUEST_TIMEOUT_SECONDS,
        max_retries=1,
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

    endpoint, deployment = ai_configuration()
    configured = bool(endpoint and deployment)
    return {
        "application": APP_NAME,
        "version": APP_VERSION,
        "environment": os.getenv("APP_ENVIRONMENT", "development"),
        "platform": os.getenv("APP_PLATFORM", "local"),
        "hostname": os.getenv("HOSTNAME", "localhost"),
        "ai_provider": "Azure OpenAI",
        "ai_status": "configured" if configured else "not_configured",
        "ai_deployment": deployment if configured else None,
    }


@app.post("/api/chat")
def chat(request: ChatRequest):
    """Run a short Azure OpenAI chat completion using workload identity."""
    endpoint, deployment = ai_configuration()
    parsed_endpoint = urlparse(endpoint)
    if not endpoint or parsed_endpoint.scheme != "https" or not parsed_endpoint.netloc or not deployment:
        raise HTTPException(status_code=503, detail="AI provider is not configured.")
    try:
        result = _azure_client().chat.completions.create(
            model=deployment,
            messages=[{"role": "user", "content": request.message}],
            max_tokens=256,
            timeout=REQUEST_TIMEOUT_SECONDS,
        )
        answer = result.choices[0].message.content if result.choices else None
        if not answer or not answer.strip():
            raise HTTPException(status_code=502, detail="AI provider returned an empty response.")
        return {"response": answer, "model": deployment}
    except HTTPException:
        raise
    except RateLimitError as exc:
        raise HTTPException(status_code=429, detail="AI provider is rate limited. Please retry shortly.") from exc
    except (APITimeoutError, APIConnectionError) as exc:
        raise HTTPException(status_code=504, detail="AI provider request timed out or could not connect.") from exc
    except APIStatusError as exc:
        raise HTTPException(status_code=502, detail="AI provider request failed.") from exc
    except Exception as exc:
        # Do not return credential, token or provider exception details.
        raise HTTPException(status_code=502, detail="AI provider authentication or request failed.") from exc
