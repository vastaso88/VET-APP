import json
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from apps.api.main import app
from apps.api.routes import did_you_know

CARDS = Path(__file__).parents[2] / "apps/mobile_app/assets/did_you_know/cards.json"


def test_no_card_is_withdrawn_today_and_the_list_needs_no_account() -> None:
    response = TestClient(app).get("/did-you-know/withdrawn")

    assert response.status_code == 200
    assert response.json() == {"ids": [], "hosts": []}


def test_withdrawn_cards_and_hosts_reach_the_app(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(did_you_know, "WITHDRAWN_CARD_IDS", ("AM2",))
    monkeypatch.setattr(did_you_know, "WITHDRAWN_HOSTS", ("example.com",))

    body = TestClient(app).get("/did-you-know/withdrawn").json()

    assert body == {"ids": ["AM2"], "hosts": ["example.com"]}


def test_only_reading_is_allowed() -> None:
    assert TestClient(app).post("/did-you-know/withdrawn", json={"ids": ["AM2"]}).status_code == 405


def test_the_public_file_of_the_cards_holds_no_proof_and_no_card_that_is_off() -> None:
    cards = json.loads(CARDS.read_text(encoding="utf-8"))["cards"]
    allowed = {
        "id", "category", "animal", "route", "owners_only",
        "valid_until", "title", "text", "source",
    }  # fmt: skip

    assert {card["route"] for card in cards} == {"B1", "open"}
    assert all(set(card) <= allowed for card in cards)
    assert len({card["id"] for card in cards}) == len(cards)
