import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/app.dart';
import 'package:vet_app_mobile/app/config/app_bootstrap_state.dart';
import 'package:vet_app_mobile/app/router/app_router.dart';
import 'package:vet_app_mobile/app/theme/phone_palette.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/settings/data/theme_choice_store.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';

void main() {
  final store = ThemeChoiceStore.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await store.clear();
  });
  tearDown(() => AppColors.use(AppPalette.light));

  test('like the phone from the start, kept on the phone, forgotten at sign-out', () async {
    expect(store.mode, ThemeMode.system);
    await store.update(ThemeMode.dark);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(ThemeChoiceStore.storageKey), 'dark');
    await store.clear();
    expect(store.mode, ThemeMode.system);
    expect(preferences.containsKey(ThemeChoiceStore.storageKey), isFalse);
  });

  testWidgets('the whole app moves at once and stays there when the phone changes',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(VetApp(
      bootstrapState: AppBootstrapState(
        runtimeConfig: const AppRuntimeConfigLoader().load(),
        supabaseEnabled: false,
      ),
    ));

    void expectApp(Brightness brightness) {
      final palette = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
      expect(AppColors.isDark, brightness == Brightness.dark);
      // MaterialApp's theme and AppColors never part.
      final theme = Theme.of(AppRouter.navigatorKey.currentContext!);
      expect(theme.brightness, brightness);
      expect(theme.scaffoldBackgroundColor, palette.background);
      // The phone's bar at the bottom follows too.
      final bar = tester
          .widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>))
          .firstWhere((region) => region.value.systemNavigationBarColor != null)
          .value;
      expect(bar.systemNavigationBarColor, palette.background);
      expect(bar.systemNavigationBarIconBrightness,
          brightness == Brightness.dark ? Brightness.light : Brightness.dark);
    }

    expectApp(Brightness.dark);
    // Chosen dark on a dark phone: nothing moves; the phone goes light and the app stays.
    await store.update(ThemeMode.dark);
    await tester.pump();
    expectApp(Brightness.dark);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pump();
    expectApp(Brightness.dark);
    await store.update(ThemeMode.light);
    await tester.pump();
    expectApp(Brightness.light);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump();
    expectApp(Brightness.light);
    await store.clear();
    await tester.pump();
    expectApp(Brightness.dark);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('in Settings, one tap', (tester) async {
    await initializeDateFormatting('it');
    tester.view
      ..physicalSize = const Size(900, 6000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(PhonePalette(
      clock: () => DateTime(2026, 11, 25, 12),
      builder: (_) => const MaterialApp(
        locale: Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsPage(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Aspetto'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Come il telefono'), findsOneWidget);
    await tester.tap(find.text('Scuro'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(store.mode, ThemeMode.dark);
    expect(AppColors.isDark, isTrue);
  });

  testWidgets('Abbonamento e pagamenti is there without opening a section', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsPage(),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Abbonamento e pagamenti').hitTestable(), findsOneWidget);
  });
}
