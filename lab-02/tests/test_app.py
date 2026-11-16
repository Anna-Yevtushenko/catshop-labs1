from pathlib import Path

import app as catshop


def configure_file_store(monkeypatch, tmp_path):
    counter_file = tmp_path / "data" / "visits.txt"
    monkeypatch.setattr(catshop, "DATABASE_URL", None)
    monkeypatch.setattr(catshop, "COUNTER_FILE", counter_file)
    return counter_file


def test_health_endpoint_returns_ok():
    client = catshop.app.test_client()

    response = client.get("/health")

    assert response.status_code == 200
    assert response.data == b"ok\n"


def test_ready_endpoint_reports_file_store(monkeypatch, tmp_path):
    counter_file = configure_file_store(monkeypatch, tmp_path)
    client = catshop.app.test_client()

    response = client.get("/ready")

    assert response.status_code == 200
    assert response.json == {"ready": True, "store": f"file:{counter_file}"}


def test_ready_endpoint_returns_503_when_file_store_is_unavailable(monkeypatch, tmp_path):
    blocked_path = tmp_path / "not-a-directory"
    blocked_path.write_text("file blocks directory creation")
    monkeypatch.setattr(catshop, "DATABASE_URL", None)
    monkeypatch.setattr(catshop, "COUNTER_FILE", blocked_path / "visits.txt")
    client = catshop.app.test_client()

    response = client.get("/ready")

    assert response.status_code == 503
    assert response.json["ready"] is False


def test_visits_endpoint_starts_counter_at_one(monkeypatch, tmp_path):
    configure_file_store(monkeypatch, tmp_path)
    client = catshop.app.test_client()

    response = client.get("/visits")

    assert response.status_code == 200
    assert response.json == {"visits": 1, "store": "file"}


def test_visits_endpoint_increments_counter(monkeypatch, tmp_path):
    configure_file_store(monkeypatch, tmp_path)
    client = catshop.app.test_client()

    client.get("/visits")
    response = client.get("/visits")

    assert response.status_code == 200
    assert response.json == {"visits": 2, "store": "file"}


def test_price_endpoint_returns_502_when_partner_is_unavailable(monkeypatch):
    def unavailable_partner(*args, **kwargs):
        raise catshop.requests.ConnectionError("partner unavailable")

    monkeypatch.setattr(catshop.requests, "get", unavailable_partner)
    client = catshop.app.test_client()

    response = client.get("/price/MK-II")

    assert response.status_code == 502
    assert response.json["sku"] == "MK-II"
    assert response.json["error"] == "ConnectionError"
