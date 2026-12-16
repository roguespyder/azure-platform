"""Validate the public application contract."""

from fastapi.testclient import TestClient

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


def test_unconfigured_ai_provider():
    response = client.post("/api/chat", json={"message": "Hello"})
    assert response.status_code == 503


def test_empty_message_rejected():
    response = client.post("/api/chat", json={"message": ""})
    assert response.status_code == 422


def test_oversized_message_rejected():
    response = client.post("/api/chat", json={"message": "x" * 4001})
    assert response.status_code == 422
