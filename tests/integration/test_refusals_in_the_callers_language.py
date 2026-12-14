"""Collaudo giro 2 (Thomas, German): some refusals of the Mercatino came in Italian, and the
date window of the events in English. Each one now carries a stable `code` and a `message` in
the caller's language, while `detail` stays what the installed apps compare."""

from collections.abc import Iterator
from datetime import UTC, date, datetime, timedelta

import pytest
from fastapi.testclient import TestClient

from apps.api.dependencies.container import get_container
from apps.api.main import app
from packages.core.application.ports.auth_provider import AuthenticatedUser
from packages.core.domain.localization import translate

OWNER = "33333333-3333-4333-8333-333333333333"
AD = {
    "title": "Cuccia imbottita",
    "category": "kennels_carriers",
    "condition": "good",
    "latitude": 45.4642,
    "longitude": 9.1900,
    "private_seller_declared": True,
}
GERMAN = {"Accept-Language": "de"}


@pytest.fixture
def client(monkeypatch: pytest.MonkeyPatch) -> Iterator[TestClient]:
    monkeypatch.setenv("SUBSCRIPTION_TEST_PLAN", "pro")
    inner = get_container().auth_provider._inner  # type: ignore[attr-defined]
    monkeypatch.setattr(
        inner,
        "get_current_user",
        lambda: AuthenticatedUser(id=OWNER, email="owner@example.com", preferred_locale="it"),
    )
    client = TestClient(app)
    today = datetime.now(UTC).date()
    birth = today.replace(year=today.year - 30).isoformat()
    assert client.post("/account/age", json={"birth_date": birth}).status_code == 200
    yield client


@pytest.mark.parametrize(
    ("change", "code", "german", "detail"),
    [
        (
            {"title": "Vendo cuccioli"},
            "marketplace_animals_refused",
            "keine Tiere",
            "Sul Mercatino si vendono solo oggetti per animali, non animali.",
        ),
        (
            {"description": "Scrivete a mario@example.com"},
            "marketplace_contacts_refused",
            "E-Mail-Adressen",
            "Nell'annuncio non inserire telefoni, email, siti web o profili social.",
        ),
        (
            {"title": "Collare antipulci Seresto"},
            "content_refused",
            "Anzeige nicht veröffentlicht",
            None,
        ),
        (
            {"photo_urls": ["https://example.com/foto.jpg"]},
            "photo_refused",
            "nur über die App",
            "Le foto di un annuncio si possono caricare solo dall'app.",
        ),
        (
            {"country": "ZZ"},
            "marketplace_country_unsupported",
            "Land",
            "Paese non supportato per il Mercatino.",
        ),
    ],
)
def test_a_refused_ad_is_explained_in_german(
    client: TestClient, change: dict[str, object], code: str, german: str, detail: str | None
) -> None:
    refused = client.post("/marketplace/listings", json={**AD, **change}, headers=GERMAN)

    assert refused.status_code == 400, refused.text
    body = refused.json()
    assert body["code"] == code
    assert german in body["message"]
    if detail is not None:
        assert body["detail"] == detail, "the installed apps still compare the Italian sentence"


def test_an_ad_that_can_no_longer_be_edited_says_so_in_german(client: TestClient) -> None:
    published = client.post("/marketplace/listings", json=AD)
    assert published.status_code == 200, published.text
    listing_id = published.json()["listing"]["id"]
    repository = get_container().marketplace_listing_repository
    listing = repository.get(listing_id)
    assert listing is not None
    repository.save(listing.model_copy(update={"status": "removed"}))

    refused = client.put(f"/marketplace/listings/{listing_id}", json=AD, headers=GERMAN)

    assert refused.status_code == 400
    body = refused.json()
    assert body["code"] == "marketplace_listing_not_editable"
    assert body["message"] == "Diese Anzeige kann nicht mehr bearbeitet werden."
    assert body["detail"] == "Questo annuncio non si può più modificare."


def test_a_radius_out_of_range_is_explained_in_german(client: TestClient) -> None:
    refused = client.get(
        "/marketplace/listings",
        params={"latitude": 45.46, "longitude": 9.19, "radius_km": 5000},
        headers=GERMAN,
    )

    assert refused.status_code == 400
    body = refused.json()
    assert body["code"] == "marketplace_radius_invalid"
    assert body["message"].startswith("Der Suchradius muss zwischen")


@pytest.mark.parametrize(
    ("start", "end", "code", "german"),
    [
        (10, 0, "events_window_reversed", "Das Ende des Zeitraums liegt vor seinem Beginn."),
        (0, 500, "events_window_too_wide", "Der Zeitraum ist zu lang: höchstens 400 Tage."),
    ],
)
def test_a_wrong_window_of_the_events_is_explained_in_german(
    client: TestClient, start: int, end: int, code: str, german: str
) -> None:
    today = date.today()
    refused = client.get(
        "/events",
        params={
            "country": "IT",
            "from": (today + timedelta(days=start)).isoformat(),
            "to": (today + timedelta(days=end)).isoformat(),
        },
        headers=GERMAN,
    )

    assert refused.status_code == 400
    body = refused.json()
    assert (body["code"], body["message"]) == (code, german)


def test_without_a_language_in_the_request_the_accounts_own_is_used(client: TestClient) -> None:
    refused = client.post("/marketplace/listings", json={**AD, "country": "ZZ"})

    assert refused.json()["message"] == translate("marketplace_country_unsupported", "it")
