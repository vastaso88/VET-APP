import 'dart:math' as math;

import 'coordinates.dart';

const double _earthRadiusMeters = 6371008.8;

/// Mirrors packages/core/domain/geo/models.py:haversine_distance_km (here
/// in meters directly). The mobile app writes straight to Supabase with
/// no backend API in between, so this Dart copy is what actually runs for
/// every "distance to me" computation on the client.
double haversineMeters(Coordinates a, Coordinates b) {
  final lat1 = a.latitude * math.pi / 180;
  final lat2 = b.latitude * math.pi / 180;
  final deltaLat = (b.latitude - a.latitude) * math.pi / 180;
  final deltaLon = (b.longitude - a.longitude) * math.pi / 180;

  final h = math.pow(math.sin(deltaLat / 2), 2) +
      math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLon / 2), 2);
  return 2 * _earthRadiusMeters * math.asin(math.sqrt(h));
}
