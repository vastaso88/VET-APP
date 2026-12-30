import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/location/domain/geo_math.dart';

void main() {
  test('haversineMeters is zero for identical points', () {
    const point = Coordinates(latitude: 41.9028, longitude: 12.4964);

    expect(haversineMeters(point, point), 0);
  });
}
