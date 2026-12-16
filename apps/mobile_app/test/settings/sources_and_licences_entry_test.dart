import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/features/settings/presentation/sources_and_licences.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// Settings → Info → «Fonti e licenze» (docs/compliance/20 §4.5): beside
/// «Fonti dati», hidden until the site page is online.
Future<void> _openInfo(WidgetTester tester, {required bool show}) async {
  tester.view.physicalSize = const Size(900, 6000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('it'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: SettingsPage(showSourcesAndLicences: show),
  ));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.text('INFO'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(() => initializeDateFormatting('it'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the entry is off unless the build says the page is online', () {
    expect(sourcesPageOnline, isFalse);
    expect(
      sourcesAndLicencesPage.toString(),
      'https://quokkapet.net/it/fonti-e-licenze/',
    );
  });

  testWidgets('with the page online the entry sits under «Fonti dati»', (tester) async {
    await _openInfo(tester, show: true);

    expect(find.text('Fonti e licenze'), findsOneWidget);
    expect(find.text('Autori e licenze dei documenti usati da Quokka'), findsOneWidget);
    final dataSources = tester.getTopLeft(find.text('Fonti dati')).dy;
    expect(tester.getTopLeft(find.text('Fonti e licenze')).dy, greaterThan(dataSources));
  });

  testWidgets('before the page is online there is no entry', (tester) async {
    await _openInfo(tester, show: false);

    expect(find.text('Fonti dati'), findsOneWidget);
    expect(find.text('Fonti e licenze'), findsNothing);
  });

  testWidgets('every language has the entry\'s words', (tester) async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(l10n.settingsSourcesLicencesTitle, isNotEmpty, reason: '$locale');
      expect(l10n.settingsSourcesLicencesSubtitle, isNotEmpty, reason: '$locale');
    }
  });
}
