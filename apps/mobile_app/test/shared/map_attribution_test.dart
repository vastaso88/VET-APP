import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/maps/map_attribution.dart';
import 'package:vet_app_mobile/shared/maps/map_tiles.dart';

/// OpenStreetMap's tile usage policy (operations.osmfoundation.org/policies/tiles, read by the
/// Orchestrator on 12/12/2026): credit always visible bottom right and never behind a button,
/// no prefetching, tiles cached for at least 7 days.

Widget _map(Widget credit, {Locale locale = const Locale('it')}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        body: SizedBox(
          width: 800,
          height: 300,
          child: FlutterMap(
            options: const MapOptions(),
            children: [credit],
          ),
        ),
      ),
    );

final _links = find.byWidgetPredicate((w) => w is Semantics && w.properties.link == true);

final _foldedCredit = RegExp(r'(Rich|Simple)AttributionWidget\(');

void main() {
  testWidgets('the credit and the report link are on screen, bottom right, with no tap',
      (tester) async {
    await tester.pumpWidget(_map(const QuokkaMapAttribution()));

    final credit = find.text('© OpenStreetMap contributors');
    expect(credit, findsOneWidget);
    expect(find.text('Segnala un errore della mappa'), findsOneWidget);
    expect(_links, findsNWidgets(2));
    final box = tester.getRect(find.byType(DecoratedBox).last);
    expect(box.right, closeTo(800, 0.5));
    expect(box.bottom, closeTo(300, 0.5));
    expect(box.height, lessThanOrEqualTo(kMapAttributionHeight));
    expect(box.height, lessThan(kMapAttributionHeight / 2 + 4)); // one line when there is room
  });

  testWidgets('the report link speaks the app language', (tester) async {
    await tester.pumpWidget(_map(const QuokkaMapAttribution(), locale: const Locale('de')));
    expect(find.text('Kartenfehler melden'), findsOneWidget);
  });

  testWidgets('a thumbnail shows the credit alone and lets taps through to its card',
      (tester) async {
    await tester.pumpWidget(
      _map(const QuokkaMapAttribution(compact: true, otherSources: ['CARTO'])),
    );

    expect(find.text('© OpenStreetMap contributors · CARTO'), findsOneWidget);
    expect(find.text('Segnala un errore della mappa'), findsNothing);
    expect(_links, findsNothing);
  });

  testWidgets('tiles: only those on screen, kept at least 7 days', (tester) async {
    final layer = quokkaTileLayer(urlTemplate: 'https://tile.example.com/{z}/{x}/{y}.png');

    expect(layer.panBuffer, 0);
    expect(kMinimumTileFreshAge, greaterThanOrEqualTo(const Duration(days: 7)));
  });

  test('no map of the app folds its credit into a button', () {
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => _foldedCredit.hasMatch(file.readAsStringSync()))
        .map((file) => file.path)
        .toList();
    expect(offenders, isEmpty);
  });
}
