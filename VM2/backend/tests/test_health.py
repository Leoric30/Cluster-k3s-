"""Pruebas que no necesitan PostgreSQL.  pip install -r requirements-dev.txt && pytest"""
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)  # sin "with": no abre el pool de BD


def test_health():
    r = client.get("/api/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"


def test_nota_vacia_rechazada():
    r = client.post("/api/notas", json={"texto": ""})
    assert r.status_code == 422
