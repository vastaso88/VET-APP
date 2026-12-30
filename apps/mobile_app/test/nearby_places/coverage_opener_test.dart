import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/location/data/device_location_service.dart';
import 'package:vet_app_mobile/features/location/data/location_preference_store.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/nearby_places/data/coverage_opener.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';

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

class _Gps implements LocationSampler {
  _Gps(this.position);

  Coordinates? position;
  int readings = 0;

  @override
  Future<DeviceLocationResult> requestCurrentPosition() async {
    readings++;
    return position == null
        ? const DeviceLocationResult.failure(LocationRequestFailure.permissionDenied)
        : DeviceLocationResult.success(position);
  }
}

const _utrecht = Coordinates(latitude: 52.09, longitude: 5.12);
const _berlin = Coordinates(latitude: 52.52, longitude: 13.4);

void main() {
  final store = LocationPreferenceStore.instance;
  late List<double> asked;
  late List<Map<String, Object>> answers;
  late DateTime now;
  late CoverageOpener opener;

  CoverageOpener build(_Gps gps, {int status = 200}) => CoverageOpener(
        client: MockClient((request) async {
          expect(request.url.toString(), 'https://api.test/local-services/coverage/open');
          asked.add((jsonDecode(request.body) as Map<String, dynamic>)['latitude'] as double);
          final answer = answers.isEmpty ? {'status': 'covered', 'more': false} : answers.removeAt(0);
          return http.Response(jsonEncode(answer), status);
        }),
        configLoader: const _ConfigWithBackend(),
        tokenProvider: () => 'jwt',
        sampler: gps,
        store: store,
        clock: () => now,
      );

  Map<String, Object> imported(double radius, {required bool more}) =>
      {'status': 'imported', 'radius_km': radius, 'more': more};

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await store.clear();
    asked = [];
    answers = [];
    now = DateTime(2026, 12, 31, 9);
  });
  tearDown(() => opener.reset());

  test('the bubble widens until the backend says it is done, telling the page each time', () async {
    answers = [imported(2, more: true), imported(6, more: true), imported(15, more: false)];
    opener = build(_Gps(_utrecht));
    var updates = 0;
    opener.addListener(() => updates++);
    await opener.appOpened();
    expect(asked, [52.09, 52.09, 52.09]);
    expect(updates, 3);
    expect(store.preference.current, _utrecht);
  });

  test('a radius that does not grow, or an error, ends it', () async {
    answers = [imported(2, more: true), imported(2, more: true)];
    opener = build(_Gps(_utrecht));
    await opener.appOpened();
    expect(asked, hasLength(2));

    opener.reset();
    opener = build(_Gps(_utrecht), status: 502);
    await opener.appOpened();
    expect(asked, hasLength(3));
  });

  test('movements start nothing: one reading per opening, a new one on another day', () async {
    final gps = _Gps(_utrecht);
    opener = build(gps);
    await opener.appOpened();
    await store.update(store.preference.copyWith(current: _berlin));
    await opener.appResumed();
    expect((gps.readings, asked.length), (1, 1));

    now = now.add(const Duration(days: 1));
    gps.position = _berlin;
    await opener.appResumed();
    expect(asked, [52.09, 52.52]);
  });

  test('a new owner without a position is served as soon as they give one', () async {
    opener = build(_Gps(null));
    await opener.appOpened();
    expect(asked, isEmpty);
    await store.update(store.preference.copyWith(current: _utrecht));
    await store.update(store.preference.copyWith(current: _berlin));
    await pumpEventQueue();
    expect(asked, [52.09]);
  });

  test('a new home counts as a move, and the home is used without the GPS', () async {
    await store.update(
      const UserLocationPreference(mode: LocationMode.homeResidence, home: _utrecht),
    );
    final gps = _Gps(_berlin);
    opener = build(gps);
    await opener.appOpened();
    await store.update(store.preference.copyWith(home: _berlin));
    await pumpEventQueue();
    expect(asked, [52.09, 52.52]);
    expect(gps.readings, 0);
  });

  test('after the sign-out nothing is asked', () async {
    opener = build(_Gps(_utrecht));
    await opener.appOpened();
    opener.reset();
    now = now.add(const Duration(days: 1));
    await opener.appResumed();
    await store.update(const UserLocationPreference(home: _berlin));
    await pumpEventQueue();
    expect(asked, hasLength(1));
  });
}
