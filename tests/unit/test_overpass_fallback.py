import io
import json
import re
from typing import Any
from urllib import error, parse

import pytest

from packages.core.application.services.request_radar_places_ingestion import (
    RequestRadarPlacesIngestionInput,
)
from packages.infrastructure.radar_places import overpass_places_source
from packages.infrastructure.radar_places.overpass_places_source import (
    OverpassRadarPlacesSource,
)
from packages.shared.config import external_hosts
from packages.shared.config.settings import Settings
from packages.shared.errors.base import ProviderError

_REQUEST = RequestRadarPlacesIngestionInput(
    owner_id="shared",
    center_latitude=45.45,
    center_longitude=9.2,
    radius_km=15,
    freshness_ttl_hours=168,
)


class _OkResponse:
    def __enter__(self) -> "_OkResponse":
        return self

    def __exit__(self, *_: object) -> None:
        return None

    def read(self) -> bytes:
        element = {
            "type": "node",
            "id": 7,
            "lat": 45.46,
            "lon": 9.19,
            "tags": {"amenity": "veterinary", "name": "Veterinario di riserva"},
        }
        return json.dumps({"elements": [element]}).encode("utf-8")


def _settings() -> Settings:
    return Settings(
        ENVIRONMENT="test",
        OVERPASS_BASE_URL="https://main.example/api/interpreter",
        OVERPASS_FALLBACK_URLS=["https://mirror.example/api/interpreter"],
    )


def _overloaded(url: str) -> error.HTTPError:
    return error.HTTPError(url, 504, "Gateway Timeout", None, io.BytesIO(b"busy"))  # type: ignore[arg-type]


def test_falls_back_to_the_mirror_when_the_main_server_is_overloaded(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    called: list[str] = []

    def fake_urlopen(http_request: Any, timeout: float) -> _OkResponse:
        called.append(http_request.full_url)
        if "main.example" in http_request.full_url:
            raise _overloaded(http_request.full_url)
        return _OkResponse()

    monkeypatch.setattr(overpass_places_source.request, "urlopen", fake_urlopen)

    places = OverpassRadarPlacesSource(_settings()).fetch_places(_REQUEST)

    assert called == [
        "https://main.example/api/interpreter",
        "https://mirror.example/api/interpreter",
    ]
    assert [place.name for place in places] == ["Veterinario di riserva"]


def test_raises_the_last_error_when_every_server_fails(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    def fake_urlopen(http_request: Any, timeout: float) -> _OkResponse:
        raise _overloaded(http_request.full_url)

    monkeypatch.setattr(overpass_places_source.request, "urlopen", fake_urlopen)

    with pytest.raises(ProviderError, match="504"):
        OverpassRadarPlacesSource(_settings()).fetch_places(_REQUEST)


def test_dog_parks_are_kept_without_a_name_and_species_are_read_from_tags(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    elements = [
        {
            "type": "way",
            "id": 1,
            "center": {"lat": 45.46, "lon": 9.19},
            "tags": {"leisure": "dog_park"},
        },
        {
            "type": "node",
            "id": 2,
            "lat": 45.47,
            "lon": 9.2,
            "tags": {
                "amenity": "animal_boarding",
                "name": "Pensione Fido",
                "animal_boarding": "dog;cat",
                "opening_hours": "Mo-Sa 08:00-19:00",
            },
        },
    ]

    class _Response(_OkResponse):
        def read(self) -> bytes:
            return json.dumps({"elements": elements}).encode("utf-8")

    monkeypatch.setattr(
        overpass_places_source.request, "urlopen", lambda http_request, timeout: _Response()
    )

    park, boarding = OverpassRadarPlacesSource(_settings()).fetch_places(_REQUEST)

    assert (park.place_type, park.name, park.species) == ("dog_park", "Area cani", ["dog"])
    assert boarding.species == ["dog", "cat"]
    assert boarding.opening_hours == "Mo-Sa 08:00-19:00"
    assert boarding.summary is None


@pytest.mark.parametrize("status", [403, 429])
def test_a_block_stops_the_round_without_retry_or_other_server(
    monkeypatch: pytest.MonkeyPatch, caplog: pytest.LogCaptureFixture, status: int
) -> None:
    called: list[str] = []
    waits: list[float] = []

    def fake_urlopen(http_request: Any, timeout: float) -> _OkResponse:
        called.append(http_request.full_url)
        raise error.HTTPError(
            http_request.full_url,
            status,
            "Blocked",
            None,  # type: ignore[arg-type]
            io.BytesIO(b"no"),
        )

    monkeypatch.setattr(overpass_places_source.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(overpass_places_source.time, "sleep", waits.append)
    monkeypatch.setattr(overpass_places_source, "_stopped_hosts", set())
    source = OverpassRadarPlacesSource(_settings())

    with caplog.at_level("WARNING"), pytest.raises(ProviderError, match=str(status)):
        source.fetch_places(_REQUEST)
    assert called == ["https://main.example/api/interpreter"]
    assert waits == []
    # the list the warning sends a person to is there
    named = re.search(r"add it to ([A-Z_]+)", caplog.text)
    assert named and isinstance(getattr(external_hosts, named[1]), dict)

    # The stopped host is not asked again by this process; the mirror is,
    # in a later round, only because it never refused.
    called.clear()
    with pytest.raises(ProviderError):
        source.fetch_places(_REQUEST)
    assert called == ["https://mirror.example/api/interpreter"]


def test_declared_query_timeout_grows_with_the_radius(monkeypatch: pytest.MonkeyPatch) -> None:
    bodies: list[str] = []

    def fake_urlopen(http_request: Any, timeout: float) -> _OkResponse:
        bodies.append(parse.unquote_plus(http_request.data.decode("utf-8")))
        return _OkResponse()

    monkeypatch.setattr(overpass_places_source.request, "urlopen", fake_urlopen)
    source = OverpassRadarPlacesSource(_settings())

    source.fetch_places(_REQUEST.model_copy(update={"radius_km": 14}))
    source.fetch_places(_REQUEST.model_copy(update={"radius_km": 64}))

    assert "[timeout:15]" in bodies[0]
    assert "[timeout:39]" in bodies[1]


def test_unnamed_places_get_a_generic_name_instead_of_being_dropped(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    elements = [
        {"type": "node", "id": 1, "lat": 45.46, "lon": 9.19, "tags": {"amenity": "veterinary"}},
        {"type": "node", "id": 2, "lat": 45.46, "lon": 9.19, "tags": {"shop": "pet_grooming"}},
    ]

    class _Response(_OkResponse):
        def read(self) -> bytes:
            return json.dumps({"elements": elements}).encode("utf-8")

    monkeypatch.setattr(
        overpass_places_source.request, "urlopen", lambda http_request, timeout: _Response()
    )

    places = OverpassRadarPlacesSource(_settings()).fetch_places(_REQUEST)

    assert [place.name for place in places] == ["Veterinario", "Toelettatura"]
