import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/location/data/address_geocoder.dart';
import 'package:vet_app_mobile/features/location/data/device_location_service.dart';
import 'package:vet_app_mobile/features/location/data/home_country.dart';
import 'package:vet_app_mobile/features/location/data/location_preference_store.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/location/presentation/center_pin_map_picker.dart';
import 'package:vet_app_mobile/features/nearby_places/data/reverse_geocoder.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/location_picker_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// QK-24: the map with a fixed pin, shared by "Segnala un luogo mancante" and the
/// home-address picker. The report screen's own cases are in
/// test/nearby_places/radar_contributions_test.dart.

const _milan = Coordinates(latitude: 45.4642, longitude: 9.1900);

/// Answers with a fixed address and remembers the point it was asked about.
class _RecordingGeocoder extends ReverseGeocoder {
  Coordinates? asked;

  @override
  Future<({String? label, String? countryCode, String? city})?> placeOf(
      Coordinates position) async {
    asked = position;
    return (label: 'Via Esempio 10, Milano', countryCode: 'IT', city: 'Milano');
  }
}

class _Gps implements LocationSampler {
  const _Gps(this.result);

  final DeviceLocationResult result;

  @override
  Future<DeviceLocationResult> requestCurrentPosition() async => result;
}

const _rome = Coordinates(latitude: 41.9028, longitude: 12.4964);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The map's own drag, enough to move the centre.
Future<void> _pan(WidgetTester tester) async {
  await tester.drag(find.byType(FlutterMap), const Offset(-120, 80));
  await _settle(tester);
}

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

bool _movedFromMilan(Coordinates c) =>
    c.latitude != _milan.latitude || c.longitude != _milan.longitude;

void main() {
  testWidgets('the picker starts on the given centre and shows the pin and the map credit',
      (tester) async {
    final centres = <Coordinates>[];
    await tester.pumpWidget(
      _app(CenterPinMapPicker(initialPosition: _milan, onCenterChanged: centres.add)),
    );
    await _settle(tester);

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.initialCenter.latitude, _milan.latitude);
    expect(map.options.initialCenter.longitude, _milan.longitude);
    expect(find.byIcon(Icons.location_on), findsOneWidget);
    // OSM's tile policy: the credit is on screen without any tap.
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    expect(find.text('Segnala un errore della mappa'), findsOneWidget);
  });

  testWidgets('panning the map reports the new centre; the pin stays where it is', (tester) async {
    final centres = <Coordinates>[];
    await tester.pumpWidget(
      _app(CenterPinMapPicker(initialPosition: _milan, onCenterChanged: centres.add)),
    );
    await _settle(tester);
    final pinBefore = tester.getCenter(find.byIcon(Icons.location_on));

    await _pan(tester);

    expect(centres, isNotEmpty);
    expect(_movedFromMilan(centres.last), isTrue);
    expect(tester.getCenter(find.byIcon(Icons.location_on)), pinBefore);
  });

  group('home-address picker (Impostazioni)', () {
    Future<GeocodedAddress?> openAndAct(
      WidgetTester tester,
      _RecordingGeocoder geocoder,
      Future<void> Function() act,
    ) async {
      GeocodedAddress? result;
      var closed = false;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<GeocodedAddress>(
                  MaterialPageRoute(
                    builder: (_) =>
                        LocationPickerPage(initialPosition: _milan, reverseGeocoder: geocoder),
                  ),
                );
                closed = true;
              },
              child: const Text('apri'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('apri'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      await act();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 400));
      expect(closed, isTrue);
      return result;
    }

    testWidgets('confirming without moving gives the starting point', (tester) async {
      final geocoder = _RecordingGeocoder();
      final result = await openAndAct(tester, geocoder, () async {
        expect(find.byType(CenterPinMapPicker), findsOneWidget);
        await tester.tap(find.byType(FilledButton));
      });

      expect(result!.coordinates.latitude, _milan.latitude);
      expect(result.coordinates.longitude, _milan.longitude);
      expect(result.displayLabel, 'Via Esempio 10, Milano');
      // «Stai partendo?» starts from the country of the residence.
      expect(result.countryCode, 'IT');
      expect(result.city, 'Milano');
    });

    test('a residence saved without its country gets it once', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocationPreferenceStore.instance;
      await store.clear();
      addTearDown(store.clear);
      expect(await homeCountry(geocoder: _RecordingGeocoder()), isNull);

      await store.update(const UserLocationPreference(home: _milan, homeLabel: 'Casa'));
      final geocoder = _RecordingGeocoder();
      expect(await homeCountry(geocoder: geocoder), 'IT');
      expect(geocoder.asked, _milan);
      expect(store.preference.homeCountryCode, 'IT');
      expect(store.preference.homeLabel, 'Casa');

      final again = _RecordingGeocoder();
      expect(await homeCountry(geocoder: again), 'IT');
      expect(again.asked, isNull);
    });

    testWidgets('after panning, the confirmed point is the one under the pin', (tester) async {
      final geocoder = _RecordingGeocoder();
      final result = await openAndAct(tester, geocoder, () async {
        await _pan(tester);
        await tester.tap(find.byType(FilledButton));
      });

      expect(_movedFromMilan(result!.coordinates), isTrue);
      expect(geocoder.asked!.latitude, result.coordinates.latitude);
      expect(geocoder.asked!.longitude, result.coordinates.longitude);
    });

    testWidgets('one tap brings the pin to where the phone is, and it is confirmed as usual',
        (tester) async {
      final geocoder = _RecordingGeocoder();
      GeocodedAddress? result;
      await tester.pumpWidget(_app(Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await Navigator.of(context).push<GeocodedAddress>(
            MaterialPageRoute(
              builder: (_) => LocationPickerPage(
                initialPosition: _milan,
                reverseGeocoder: geocoder,
                locationSampler: const _Gps(DeviceLocationResult.success(_rome)),
              ),
            ),
          ),
          child: const Text('apri'),
        ),
      )));
      await tester.tap(find.text('apri'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      await tester.tap(find.byTooltip('Centra sulla mia posizione'));
      await _settle(tester);
      expect(geocoder.asked, isNull, reason: 'the position alone sends nothing');

      await tester.tap(find.byType(FilledButton));
      await _settle(tester);
      expect(result!.coordinates.latitude, closeTo(_rome.latitude, 1e-6));
      expect(result!.coordinates.longitude, closeTo(_rome.longitude, 1e-6));
    });

    testWidgets('without a position it says why and the map stays', (tester) async {
      final centres = <Coordinates>[];
      await tester.pumpWidget(_app(Scaffold(
        body: CenterPinMapPicker(
          initialPosition: _milan,
          onCenterChanged: centres.add,
          locationSampler: const _Gps(
              DeviceLocationResult.failure(LocationRequestFailure.serviceDisabled)),
        ),
      )));
      await _settle(tester);
      await tester.tap(find.byTooltip('Centra sulla mia posizione'));
      await _settle(tester);
      expect(find.text('La localizzazione è disattivata sul dispositivo.'), findsOneWidget);
      expect(centres.where(_movedFromMilan), isEmpty);
    });

    testWidgets('going back without confirming gives nothing and asks nothing', (tester) async {
      final geocoder = _RecordingGeocoder();
      final result = await openAndAct(tester, geocoder, () async {
        await _pan(tester);
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
      });

      expect(result, isNull);
      expect(geocoder.asked, isNull);
    });

    testWidgets('the map credit is visible on this screen too', (tester) async {
      await tester.pumpWidget(
        _app(LocationPickerPage(initialPosition: _milan, reverseGeocoder: _RecordingGeocoder())),
      );
      await _settle(tester);

      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
      expect(find.byIcon(Icons.location_on), findsOneWidget);
    });
  });
}
