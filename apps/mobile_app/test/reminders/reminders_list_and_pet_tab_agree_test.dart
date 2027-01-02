import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/reminders/application/course_dose_service.dart';
import 'package:vet_app_mobile/features/reminders/application/reminder_completion_service.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/course_doses.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_completion.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/done_mark.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// Collaudo giro 2: after "Fatto?" the reminders list dropped a recorded vaccine
/// and a course answered "Non fatto", while Dante's Promemoria tab kept showing
/// both as open, even after a reload. The calendar and the pet's tab must
/// say the same thing after every answer.

const _pet = PetProfile(
  id: 'agree-dante',
  name: 'Dante',
  species: 'Cane',
  breed: 'Barboncino',
  birthDateLabel: '',
  sex: 'Maschio',
  weightLabel: '',
  medicalNote: '',
  healthBadge: '',
  nextVisitLabel: '',
  avatarEmoji: 'D',
  accentColor: Colors.white,
  identityColor: Colors.brown,
);

const _vaccine = 'Richiamo vaccino annuale';
const _yearly = 'Vaccino ogni anno';
const _courseAhead = 'Compressa antiparassitaria';
const _courseEnded = 'Sciroppo finito';

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<Set<String>> _shownIn(WidgetTester tester, Widget page, Iterable<String> titles) async {
  await tester.pumpWidget(_app(page));
  await _settle(tester);
  // Those done stay in the calendar with a tick: here only what is to be done.
  final done = {
    for (final tile in find
        .ancestor(
          of: find.byWidgetPredicate((widget) => widget is ReminderDoneMark && widget.done),
          matching: find.byType(InkWell),
        )
        .evaluate())
      for (final title in titles)
        if (find.descendant(of: find.byWidget(tile.widget), matching: find.text(title))
            .evaluate()
            .isNotEmpty)
          title,
  };
  final shown = {
    for (final title in titles)
      if (find.text(title).evaluate().length > (done.contains(title) ? 1 : 0)) title,
  };
  await tester.pumpWidget(const SizedBox());
  return shown;
}

void main() {
  setUpAll(() => initializeDateFormatting('it'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the calendar and the pet tab agree after each answer',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 8);
    final repository = RemindersRepository();
    final service = ReminderCompletionService(now: () => now);

    ReminderEntry entry(String id, String title, EventKind kind, DateTime due,
            {int? days, IntervalUnit? unit, int? every, ReminderCategory? category}) =>
        ReminderEntry(
          id: id,
          petName: _pet.name,
          petId: _pet.id,
          title: title,
          kind: kind,
          dueAt: due,
          courseDurationDays: days,
          intervalUnit: unit,
          intervalValue: every,
          category: category ?? ReminderCategory.vaccine,
        );

    final reminders = [
      entry('agree-vaccine', _vaccine, EventKind.spot, DateTime(now.year, now.month, now.day, 18)),
      entry('agree-yearly', _yearly, EventKind.recurring, DateTime(now.year, now.month, now.day, 9),
          unit: IntervalUnit.months, every: 12),
      entry('agree-course-ahead', _courseAhead, EventKind.course, tomorrow,
          days: 6, category: ReminderCategory.therapy),
      entry('agree-course-ended', _courseEnded, EventKind.course,
          DateTime(now.year, now.month, now.day - 10, 8),
          days: 3, category: ReminderCategory.therapy),
    ];
    for (final reminder in reminders) {
      await tester.runAsync(() => repository.saveReminder(reminder));
    }
    final titles = [for (final r in reminders) r.title];
    final store = ReminderAnswersStore.instance..debugReset();
    await tester.runAsync(store.ensureLoaded);
    store.debugAskedFrom = null;
    final doses = CourseDoseService(now: () => now);

    Future<ReminderEntry> stored(String id) async =>
        (await tester.runAsync(repository.loadReminders))!.firstWhere((r) => r.id == id);

    /// Under a day of the calendar, in Dante's tab, and marked on a calendar day.
    Future<void> expectAgree(Set<String> open, String step) async {
      // Under the days they are on; the late ones are under today.
      final inList = {
        for (final day in [today, tomorrow, DateTime(now.year + 1, now.month, now.day)])
          ...await _shownIn(tester, RemindersCalendarPage(initialDay: day), titles),
      };
      final inPetTab = await _shownIn(tester, const PetDetailPage(pet: _pet), titles);
      final all = (await tester.runAsync(repository.loadReminders))!;
      final onCalendar = {
        for (final r in openReminders(all))
          if (titles.contains(r.title) &&
              Iterable.generate(800, (i) => DateTime(today.year, today.month, today.day - 30 + i))
                  .any((day) => reminderActiveOnDay(r, day)))
            r.title,
      };
      expect(inList, open, reason: 'days after $step');
      expect(inPetTab, open, reason: 'pet tab after $step');
      expect(onCalendar, open, reason: 'calendar after $step');
    }

    await expectAgree({_vaccine, _yearly, _courseAhead, _courseEnded}, 'creation');

    // "Sì, registra" on the one-off vaccine: it goes to the Storico, everywhere.
    await tester.runAsync(() => service.confirmDone(reminders[0],
        category: ReminderCategory.vaccine, eventDate: today));
    await expectAgree({_yearly, _courseAhead, _courseEnded}, 'recorded vaccine');

    // "Sì, registra" on the yearly one: it moves to next year, everywhere.
    await tester.runAsync(() => service.confirmDone(reminders[1],
        category: ReminderCategory.vaccine, eventDate: today));
    expect((await stored('agree-yearly')).dueAt.year, now.year + 1);
    await expectAgree({_yearly, _courseAhead, _courseEnded}, 'recorded yearly vaccine');

    // Days marked on the month of tomorrow.
    Future<int> marked() async {
      await tester.pumpWidget(_app(RemindersCalendarPage(initialDay: tomorrow)));
      await _settle(tester);
      final days = tester
          .widgetList<MonthDayCell>(find.byType(MonthDayCell))
          .where((cell) => cell.shown.markers.isNotEmpty)
          .length;
      await tester.pumpWidget(const SizedBox());
      return days;
    }

    final marksBefore = await marked();
    expect(marksBefore, greaterThan(0));

    // A dose not given: the course keeps its days, in the calendar and in the pet's tab.
    final ended = doses.dosesOf(reminders[3]).pastOpen;
    expect(ended, hasLength(3));
    Future<void> say(List<CourseDose> about, DoseAnswer answer) =>
        tester.runAsync(() async => (await doses.answer(about, answer)).saved);
    await say([ended.first], DoseAnswer.notGiven);
    await expectAgree({_yearly, _courseAhead, _courseEnded}, 'one dose of the ended course');
    expect(await marked(), marksBefore, reason: 'the month after one dose');

    // The last answer closes it, everywhere.
    await say(ended.skip(1).toList(), DoseAnswer.unknown);
    await expectAgree({_yearly, _courseAhead}, 'every dose of the ended course');
  });
}
