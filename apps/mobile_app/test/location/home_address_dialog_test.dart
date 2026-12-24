import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/location/data/address_geocoder.dart';
import 'package:vet_app_mobile/features/location/data/location_preference_store.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/location/presentation/home_address_dialog.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

class _Geocoder implements AddressGeocoder {
  Object? answer;
  String? askedStreet;

  @override
  Future<GeocodedAddress?> geocode({
    required String street,
    required String postalCode,
    required String city,
    required String country,
  }) async {
    askedStreet = street;
    final answer = this.answer;
    if (answer is Exception) throw answer;
    return answer as GeocodedAddress?;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocationPreferenceStore.instance.clear();
  });

  testWidgets('from Mercatino or Vicino a me: the city is enough and the page stays',
      (tester) async {
    final geocoder = _Geocoder();
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => setHomeResidence(context, useIt: true, geocoder: geocoder),
            child: const Text('Mercatino'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Mercatino'));
    await tester.pumpAndSettle();

    // Nothing written: only the city is asked for, and the red goes as one types.
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    expect(find.text('Inserisci la città'), findsOneWidget);
    expect(geocoder.askedStreet, isNull);
    // Street, postcode, city, country: the order of Italy.
    await tester.enterText(find.byType(TextFormField).at(2), 'Torino');
    await tester.pumpAndSettle();
    expect(find.text('Inserisci la città'), findsNothing);

    // The service is down: what was written is not blamed.
    geocoder.answer = const GeocodingUnavailable();
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    expect(find.text('Ora non riesco a cercare. Riprova tra poco.'), findsOneWidget);
    expect(find.textContaining('Non trovo'), findsNothing);

    geocoder.answer = null;
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Non trovo'), findsOneWidget);

    geocoder.answer = const GeocodedAddress(
      coordinates: Coordinates(latitude: 45.07, longitude: 7.68),
      displayLabel: 'Torino',
      countryCode: 'IT',
      city: 'Torino',
    );
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeAddressDialog), findsNothing);
    expect(find.text('Mercatino'), findsOneWidget);
    final saved = LocationPreferenceStore.instance.preference;
    expect(saved.mode, LocationMode.homeResidence);
    expect(saved.homeLabel, 'Torino');
    expect(saved.home?.latitude, 45.07);
  });
}
