"""The owner's position travels in the body of a POST, never in the address of the request,
which the hosting's request log keeps (docs/security/02, 2026-11-27). The old GET routes
stay for older app builds and answer the same."""

import pytest
from fastapi.testclient import TestClient

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.domain.geo.models import Coordinates
from packages.core.domain.marketplace.models import MarketplaceListing

pytestmark = pytest.mark.usefixtures("adult_everyone")

ME = {"latitude": 45.46, "longitude": 9.19}


def _seed(listing_id: str, km_north: float) -> None:
    get_container().marketplace_listing_repository.save(
        MarketplaceListing(
            id=listing_id,
            owner_id="seller",
            title=listing_id,
            category="toys",
            condition="good",
            country="IT",
            location=Coordinates(
                latitude=ME["latitude"] + km_north / 111.2, longitude=ME["longitude"]
            ),
        )
    )


def test_the_ads_around_the_buyer_come_back_from_the_body() -> None:
    _seed("body-near", 2)
    _seed("body-far", 40)
    client = TestClient(app)

    by_body = client.post("/marketplace/listings/nearby", json={**ME, "radius_km": 10})
    by_address = client.get("/marketplace/listings", params={**ME, "radius_km": 10})

    assert by_body.status_code == 200
    assert by_body.json() == by_address.json()
    ids = [item["id"] for item in by_body.json()["listings"]]
    assert "body-near" in ids and "body-far" not in ids


@pytest.mark.parametrize(
    "body",
    [
        {**ME},  # no radius
        {"latitude": 91, "longitude": 9.19, "radius_km": 10},
        {"latitude": 45.46, "longitude": 181, "radius_km": 10},
        {"radius_km": 10},
    ],
)
def test_a_wrong_body_is_refused_as_before(body: dict[str, float]) -> None:
    assert TestClient(app).post("/marketplace/listings/nearby", json=body).status_code == 422


def test_a_radius_out_of_bounds_is_refused_in_the_body_too() -> None:
    client = TestClient(app)
    for radius in (0, 0.5, 301, 5000):
        response = client.post("/marketplace/listings/nearby", json={**ME, "radius_km": radius})
        assert response.status_code == 400, radius


def test_the_places_around_a_point_come_back_from_the_body() -> None:
    client = TestClient(app)

    by_body = client.post("/local-services/places/search", json=ME)
    by_address = client.get("/local-services/places", params=ME)

    assert by_body.status_code == 200
    assert by_body.json() == by_address.json()
    assert client.post("/local-services/places/search", json={}).status_code == 422
    assert (
        client.post("/local-services/places/search", json={**ME, "per_type_limit": 401}).status_code
        == 422
    )
    too_many_types = ["veterinary"] * 51
    assert (
        client.post(
            "/local-services/places/search", json={**ME, "place_type": too_many_types}
        ).status_code
        == 422
    )
