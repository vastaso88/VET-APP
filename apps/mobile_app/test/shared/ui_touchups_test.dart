import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/dog_walks/data/dog_walks_repository.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_calendar_section.dart';
import 'package:vet_app_mobile/features/medical_records/data/medical_records_repository.dart';
import 'package:vet_app_mobile/features/medical_records/domain/record_category.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pages/record_category_page.dart';
import 'package:vet_app_mobile/features/monitoring/data/weight_measurements_repository.dart';
import 'package:vet_app_mobile/features/monitoring/presentation/pages/monitoring_tab.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_avatar.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/settings/data/unit_settings_store.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';
import 'package:vet_app_mobile/shared/widgets/empty_state.dart';

/// Tester round of December: one "Aggiungi" on an empty page, the empty state of Monitoraggio,
/// 48 px to touch on a computer too, "oggi" visible in the dark theme.
PetProfile _pet() => PetProfile(
      id: 'touchups-pet',
      name: 'Micio',
      species: 'Gatto',
      breed: '',
      birthDateLabel: '03 mar 2020',
      sex: 'Maschio',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: 'M',
      accentColor: Colors.white,
      identityColor: Colors.green,
    );

Widget _app(Widget home, {ThemeData? theme}) => MaterialApp(
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

void main() {
  setUpAll(() => initializeDateFormatting('it'));
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    UnitSettingsStore.instance.resetForTest();
    WeightMeasurementsRepository.resetForTest();
    AppColors.use(AppPalette.light);
    PetDemoStore.instance.reset();
  });
  tearDown(() => AppColors.use(AppPalette.light));

  testWidgets('empty Promemoria: one way to add, the "+" in the header', (tester) async {
    // No server: the demo reminders are the starting list, so take them all away.
    final repository = RemindersRepository();
    await tester.runAsync(() async {
      for (final reminder in await repository.loadReminders()) {
        await repository.deleteReminder(reminder.id);
      }
    });
    await tester.pumpWidget(_app(const RemindersListPage()));
    await tester.pumpAndSettle();

    expect(find.text('Nessun promemoria'), findsOneWidget);
    expect(find.byTooltip('Crea promemoria'), findsOneWidget);
    // The empty state has no button of its own.
    expect(find.descendant(of: find.byType(EmptyState), matching: find.byType(FilledButton)),
        findsNothing);
  });

  testWidgets('empty Visite: one "Aggiungi", the floating one', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 1200);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(RecordCategoryPage(
      pet: _pet(),
      category: RecordCategory.visit,
      repository: MedicalRecordsRepository(),
    )));
    await tester.pumpAndSettle();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('Aggiungi'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.descendant(of: find.byType(EmptyState), matching: find.byType(FilledButton)),
        findsNothing);
  });

  testWidgets('empty Monitoraggio uses the empty state of the app, with the animal\'s face',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 2600);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(Scaffold(
      body: MonitoringTab(
        pet: _pet(),
        repository: WeightMeasurementsRepository(ownerIdResolver: () => 'o'),
        walksRepository: DogWalksRepository(),
        now: () => DateTime(2026, 10, 14),
      ),
    )));
    await tester.pump();
    await tester.pump();

    expect(find.text('Nessuna misurazione ancora'), findsOneWidget);
    final empty = find.byType(EmptyState);
    expect(empty, findsOneWidget);
    expect(find.descendant(of: empty, matching: find.byType(PetRingAvatar)), findsOneWidget);
  });

  for (final platform in [TargetPlatform.windows, TargetPlatform.macOS, TargetPlatform.linux]) {
    testWidgets('chips and icon buttons answer on 48 px on $platform too', (tester) async {
      final theme = AppTheme.light().copyWith(platform: platform);
      expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
      await tester.pumpWidget(_app(
        Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChoiceChip(label: const Text('Tutti'), selected: false, onSelected: (_) {}),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
        ),
        theme: theme,
      ));
      expect(tester.getSize(find.byType(ChoiceChip)).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(find.byType(IconButton)).shortestSide, greaterThanOrEqualTo(48));
    });
  }

  testWidgets('today in the Home calendar is a solid accent block, in both themes', (tester) async {
    Widget chip(ThemeData theme) => _app(
          Scaffold(
            body: HomeDayChip(
              day: DateTime(2026, 11, 19),
              label: 'G',
              isToday: true,
              markers: const [],
            ),
          ),
          theme: theme,
        );
    BoxDecoration today() => tester
        .widget<Container>(
          find.descendant(of: find.byType(HomeDayChip), matching: find.byType(Container)).first,
        )
        .decoration! as BoxDecoration;

    // The soft fill of before was 1.3 to 1 on the card in the dark theme; the
    // solid accent (Home redesign, owner's choice) shows today in both.
    AppColors.use(AppPalette.dark);
    await tester.pumpWidget(chip(AppTheme.dark()));
    expect(today().color, AppPalette.dark.primary);
    expect(today().border, isNull);

    AppColors.use(AppPalette.light);
    await tester.pumpWidget(chip(AppTheme.light()));
    expect(today().color, AppPalette.light.primary);
    expect(today().border, isNull);
  });
}
