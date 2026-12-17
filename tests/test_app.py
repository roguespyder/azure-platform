"""Validate the public application contract."""

from fastapi.testclient import TestClient
from unittest.mock import MagicMock, patch
from openai import RateLimitError, APIStatusError

from app.main import app


client = TestClient(app)


def test_health():
    response = client.get("/healthz")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_readiness():
    response = client.get("/readyz")
    assert response.status_code == 200
    assert response.json()["status"] == "ready"


def test_application_information():
    response = client.get("/api/info")
    assert response.status_code == 200
    assert response.json()["application"] == "RogueSpyder Cloud AI"


def test_browser_interface():
    response = client.get("/")
    assert response.status_code == 200
    assert "Cloud AI" in response.text


def test_unconfigured_ai_provider(monkeypatch):
    monkeypatch.delenv("AZURE_OPENAI_ENDPOINT", raising=False)
    monkeypatch.delenv("AZURE_OPENAI_DEPLOYMENT", raising=False)
    response = client.post("/api/chat", json={"message": "Hello"})
    assert response.status_code == 503


def test_successful_inference(monkeypatch):
    monkeypatch.setenv("AZURE_OPENAI_ENDPOINT", "https://example.openai.azure.com/")
    monkeypatch.setenv("AZURE_OPENAI_DEPLOYMENT", "gpt-4.1-mini")
    result = MagicMock()
    result.choices = [MagicMock(message=MagicMock(content="Hello there."))]
    provider = MagicMock()
    provider.chat.completions.create.return_value = result
    with patch("app.main._azure_client", return_value=provider):
        response = client.post("/api/chat", json={"message": "Hello"})
    assert response.status_code == 200
    assert response.json()["response"] == "Hello there."
    assert response.json()["model"] == "gpt-4.1-mini"
    provider.chat.completions.create.assert_called_once()


def test_provider_rate_limit(monkeypatch):
    monkeypatch.setenv("AZURE_OPENAI_ENDPOINT", "https://example.openai.azure.com/")
    monkeypatch.setenv("AZURE_OPENAI_DEPLOYMENT", "gpt-4.1-mini")
    provider = MagicMock()
    provider.chat.completions.create.side_effect = RateLimitError(
        "private details", response=MagicMock(status_code=429, headers={}), body=None
    )
    with patch("app.main._azure_client", return_value=provider):
        response = client.post("/api/chat", json={"message": "Hello"})
    assert response.status_code == 429
    assert "private details" not in response.text


def test_provider_error_is_sanitized(monkeypatch):
    monkeypatch.setenv("AZURE_OPENAI_ENDPOINT", "https://example.openai.azure.com/")
    monkeypatch.setenv("AZURE_OPENAI_DEPLOYMENT", "gpt-4.1-mini")
    provider = MagicMock()
    provider.chat.completions.create.side_effect = RuntimeError("credential secret")
    with patch("app.main._azure_client", return_value=provider):
        response = client.post("/api/chat", json={"message": "Hello"})
    assert response.status_code == 502
    assert "credential secret" not in response.text


def test_empty_message_rejected():
    response = client.post("/api/chat", json={"message": ""})
    assert response.status_code == 422


def test_oversized_message_rejected():
    response = client.post("/api/chat", json={"message": "x" * 4001})
    assert response.status_code == 422
