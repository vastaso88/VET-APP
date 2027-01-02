import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/phone_palette.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/settings/data/festive_backgrounds_store.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

/// Reads the scene in build() under a const parent.
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) =>
      Text(AppColors.scene.scene.name, textDirection: TextDirection.ltr);
}

void main() {
  final store = FestiveBackgroundsStore.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await store.clear();
  });
  tearDown(() => AppColors.use(AppPalette.light));

  test('on from the start, kept on the phone, back to on at sign-out', () async {
    expect(store.enabled, isTrue);
    await store.update(enabled: false);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(FestiveBackgroundsStore.storageKey), isFalse);
    await store.clear();
    expect(store.enabled, isTrue);
    expect(preferences.containsKey(FestiveBackgroundsStore.storageKey), isFalse);
  });

  testWidgets('the switch changes the scene at once, the season stays', (tester) async {
    await tester.pumpWidget(PhonePalette(
      clock: () => DateTime(2026, 12, 24, 15, 40),
      builder: (_) => const _Probe(),
    ));
    expect(find.text('christmas'), findsOneWidget);
    await store.update(enabled: false);
    await tester.pump();
    expect(find.text('winter'), findsOneWidget);
    await store.update(enabled: true);
    await tester.pump();
    expect(find.text('christmas'), findsOneWidget);
  });

  testWidgets('in Settings, on from the start; turned off, it stays off', (tester) async {
    await initializeDateFormatting('it');
    tester.view
      ..physicalSize = const Size(900, 6000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsPage(),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Aspetto'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final row = find.ancestor(
      of: find.text('Sfondi delle feste'),
      matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_ToggleRow'),
    );
    final toggle = find.descendant(of: row, matching: find.byType(Switch));
    expect(tester.widget<Switch>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pump(const Duration(milliseconds: 500));
    expect(store.enabled, isFalse);
    expect(tester.widget<Switch>(toggle).value, isFalse);
  });

  testWidgets('with the app left open the scene moves on at noon and at midnight', (tester) async {
    var now = DateTime(2026, 12, 31, 11, 59);
    await tester.pumpWidget(PhonePalette(clock: () => now, builder: (_) => const _Probe()));
    expect(find.text('christmas'), findsOneWidget);
    now = DateTime(2026, 12, 31, 12, 0, 1);
    await tester.pump(const Duration(minutes: 2));
    expect(find.text('newYear'), findsOneWidget);
    now = DateTime(2027, 1, 2, 0, 0, 1);
    await tester.pump(const Duration(hours: 12, minutes: 1));
    expect(find.text('christmas'), findsOneWidget);
  });
}
