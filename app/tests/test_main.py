from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def test_root_reports_environment(monkeypatch):
    monkeypatch.setenv("APP_ENV", "dev")
    body = client.get("/").json()
    assert body["service"] == "demo-api"
    assert body["environment"] == "dev"


def test_health_endpoints():
    assert client.get("/healthz").json() == {"status": "ok"}
    ready = client.get("/readyz")
    assert ready.status_code == 200
    assert ready.json()["status"] == "ready"
