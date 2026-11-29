from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import app


def test_health():
    response = app.app.test_client().get("/health")
    assert response.status_code == 200
    assert response.data == b"ok\n"


def test_ready(tmp_path, monkeypatch):
    monkeypatch.setattr(app, "COUNTER_FILE", tmp_path / "visits.txt")
    response = app.app.test_client().get("/ready")
    assert response.status_code == 200
    assert response.json["ready"] is True


def test_visits_increases(tmp_path, monkeypatch):
    monkeypatch.setattr(app, "COUNTER_FILE", tmp_path / "visits.txt")
    client = app.app.test_client()
    assert client.get("/visits").json["visits"] == 1
    assert client.get("/visits").json["visits"] == 2
