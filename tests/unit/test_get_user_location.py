from packages.core.application.services.get_user_location import (
    GetUserLocationInput,
    GetUserLocationService,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryUserLocationRepository,
)


def test_get_user_location_returns_an_empty_default_when_none_saved() -> None:
    service = GetUserLocationService(InMemoryUserLocationRepository())

    result = service.execute(GetUserLocationInput(owner_id="user-1"))

    assert result.user_location.owner_id == "user-1"
    assert result.user_location.home is None
    assert result.user_location.current is None
