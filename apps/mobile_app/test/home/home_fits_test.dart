import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/app_text_scaler.dart';
import 'package:vet_app_mobile/design_system/responsive.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

PetProfile _pet(String name) => PetProfile(
  id: name,
  name: name,
  species: 'Gatto',
  breed: '',
  birthDateLabel: '',
  sex: '',
  weightLabel: '',
  medicalNote: '',
  healthBadge: '',
  nextVisitLabel: '',
  avatarEmoji: name[0],
  accentColor: PetDemoStore.optionForSpecies('Gatto').accentColor,
  identityColor: AppIdentityColors.coral,
);

final _luna = _pet('Luna');

class _Reminders extends RemindersRepository {
  _Reminders(this.count, {required this.mixed});

  final int count;

  /// The three kinds in the week: the bar of a course and the key of the signs
  /// are there too.
  final bool mixed;

  @override
  Future<List<ReminderEntry>> loadActiveReminders() async => [
        for (final (index, title) in ['Antiparassitario', 'Spazzolata', 'Pesata'].take(count).indexed)
          ReminderEntry(
            id: '$index',
            petName: _luna.name,
            petId: _luna.id,
            title: title,
            kind: EventKind.spot,
            dueAt: DateTime(2026, 12, 24, 17 + index, 30),
          ),
        if (mixed) ...[
          ReminderEntry(
            id: 'course',
            petName: _luna.name,
            petId: _luna.id,
            title: 'Antibiotico',
            kind: EventKind.course,
            dueAt: DateTime(2026, 12, 25, 8),
            courseDurationDays: 7,
          ),
          ReminderEntry(
            id: 'recurring',
            petName: _luna.name,
            petId: _luna.id,
            title: 'Pesata',
            kind: EventKind.recurring,
            dueAt: DateTime(2026, 12, 26, 8),
            intervalUnit: IntervalUnit.days,
            intervalValue: 7,
          ),
        ],
      ];
}

class _NoNews implements PetNewsRepository {
  @override
  Future<List<PetNewsItem>> fetchForSpecies(String species, {int limit = 2}) async => const [];
}

/// The week, the animals, the activities and «Chiedi a Quokka» are all there on the
/// common phones without scrolling, as in the drawing.
void main() {
  setUpAll(() async {
    await loadBundledAppFonts();
    await initializeDateFormatting('it');
  });

  for (final (phone, activities) in [
    (const Size(411, 890), 3),
    (const Size(390, 844), 3),
    (const Size(393, 852), 3),
    (const Size(360, 800), 2),
    (const Size(360, 780), 2),
  ]) {
    for (final mixed in [false, true]) {
      testWidgets('Home fits on a $phone phone with $activities activities'
          '${mixed ? ', a course and a recurring one' : ''}', (tester) async {
        // Less what the shell keeps: the status bar (46) and the bar below (80).
        final height = phone.height - 46 - 80;
        SharedPreferences.setMockInitialValues({});
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(phone.width, height);
        addTearDown(tester.view.reset);
        final pets = PetDemoStore.instance..reset();
        pets
          ..debugOwnerId = (() => 'owner')
          ..debugFetchRows = ((_) async => [
                for (final pet in [_luna, _pet('Dante')]) pets.petToRow(pet, 'owner'),
              ]);
        addTearDown(() => pets
          ..debugOwnerId = null
          ..debugFetchRows = null
          ..reset());
        await pets.ensureHydrated();

        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('it'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: phone,
              textScaler: AppTextScaler(
                  system: TextScaler.noScaling, appFactor: phone.width / referenceScreenWidth),
            ),
            child: child!,
          ),
          home: Scaffold(
            body: HomeDashboardPage(
              petNewsRepository: _NoNews(),
              remindersRepository: _Reminders(activities, mixed: mixed),
              clock: () => DateTime(2026, 12, 24, 15, 40),
            ),
          ),
        ));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }

        expect(find.text('Dante'), findsWidgets, reason: 'the filter of the animals is there');
        expect(find.byKey(ValueKey('home-today-${activities - 1}')), findsOneWidget);
        expect(find.byKey(const ValueKey('reminder-kinds')), mixed ? findsOneWidget : findsNothing);
        final ask = tester.getRect(find.byKey(const ValueKey('home-ask-quokka')));
        expect(ask.bottom, lessThanOrEqualTo(height - 8), reason: 'whole, clear of the bar');
        expect(ask.height, greaterThanOrEqualTo(48));
        expect(tester.getSize(find.byKey(const ValueKey('home-now-done'))).height,
            greaterThanOrEqualTo(48));
      });
    }
  }

  testWidgets('on a phone 320 wide with a text twice as large the days are all of one size',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.88)),
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320 - 32 - 3,
              child: Row(children: [
                for (final day in [11, 20, 21, 22, 26, 28, 30])
                  Expanded(
                    child: HomeDayChip(
                      day: DateTime(2026, 12, day),
                      isToday: false,
                      isPast: false,
                      shown: const CalendarDay(markers: []),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    ));
    final heights = {
      for (final day in [11, 20, 21, 22, 26, 28, 30])
        tester.getRect(find.text('$day')).height.round(),
    };
    expect(heights, hasLength(1));
  });
}
