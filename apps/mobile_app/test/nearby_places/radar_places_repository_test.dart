import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/nearby_places/data/radar_places_repository.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';

import '../territory/territory_test_helpers.dart';

class _ConfigWithBackend extends AppRuntimeConfigLoader {
  const _ConfigWithBackend();

  @override
  AppRuntimeConfig load() => const AppRuntimeConfig(
        environment: AppEnvironment.development,
        appName: 'test',
        apiBaseUrl: 'https://api.test',
        supabaseUrl: '',
        supabaseAnonKey: '',
        logLevel: 'INFO',
        enableTelemetry: false,
      );
}

const _here = Coordinates(latitude: 45.4642, longitude: 9.19);

http.Response _places() => http.Response(
      jsonEncode({
        'places': <Object>[],
        'coverage': {'coverage_key': 'catalog:none', 'status': 'partial'},
        'context': {'search_radius_km': 10, 'country': 'IT', 'coverage_level': 'live'},
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

RadarPlacesRepository _repository(MockClient client) => RadarPlacesRepository(
      client: client,
      configLoader: const _ConfigWithBackend(),
      tokenProvider: () => 'jwt',
    );

void main() {
  setUp(() async => useLanguageVariant('it'));
  tearDown(resetTerritoryForTest);

  test('the point travels in the body of a POST, never in the address', () async {
    late http.Request seen;
    final repository = _repository(MockClient((request) async {
      seen = request;
      return _places();
    }));

    final result = await repository.loadNearby(center: _here, radiusKm: 10);

    expect(result.isSuccess, isTrue);
    expect(seen.method, 'POST');
    expect(seen.url.path, '/local-services/places/search');
    expect(seen.url.query, isEmpty);
    final body = jsonDecode(seen.body) as Map<String, dynamic>;
    expect(body['latitude'], 45.4642);
    expect(body['longitude'], 9.19);
    expect(body['radius_km'], 10.0);
    expect(body['per_type_limit'], 400);
    expect(seen.headers['Authorization'], 'Bearer jwt');
  });

  test('an older backend without the POST door is asked the old way', () async {
    final seen = <String>[];
    final repository = _repository(MockClient((request) async {
      seen.add('${request.method} ${request.url.path}');
      if (request.method == 'POST') return http.Response('{"detail":"Not Found"}', 404);
      expect(request.url.queryParameters['latitude'], '45.4642');
      return _places();
    }));

    final result = await repository.loadNearby(center: _here, radiusKm: 10);

    expect(result.isSuccess, isTrue);
    expect(seen, ['POST /local-services/places/search', 'GET /local-services/places']);
  });

  test('signed out: nothing is asked', () async {
    var requests = 0;
    final repository = RadarPlacesRepository(
      client: MockClient((_) async {
        requests++;
        return _places();
      }),
      configLoader: const _ConfigWithBackend(),
      tokenProvider: () => null,
    );

    final result = await repository.loadNearby(center: _here, radiusKm: 10);

    expect(result.isSuccess, isFalse);
    expect(requests, 0);
  });
}
