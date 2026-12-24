from packages.core.domain.geo.models import Coordinates, haversine_distance_km


def test_distance_between_identical_points_is_zero() -> None:
    point = Coordinates(latitude=41.9028, longitude=12.4964)

    assert haversine_distance_km(point, point) == 0.0


def test_distance_is_symmetric() -> None:
    rome = Coordinates(latitude=41.9028, longitude=12.4964)
    milan = Coordinates(latitude=45.4642, longitude=9.1900)

    assert haversine_distance_km(rome, milan) == haversine_distance_km(milan, rome)


def test_one_degree_of_longitude_at_the_equator_is_about_111_km() -> None:
    origin = Coordinates(latitude=0, longitude=0)
    one_degree_east = Coordinates(latitude=0, longitude=1)

    distance = haversine_distance_km(origin, one_degree_east)

    assert 111.0 < distance < 111.4
