import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_app_mobile/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/done_mark.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/pet_filter_bar.dart';
import 'package:vet_app_mobile/features/settings/data/layout_settings_store.dart';
import 'package:vet_app_mobile/l10n/date_formats.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/formatters/date_input_formatter.dart';

import '../design_system/real_fonts.dart';

/// The owner, 24/12: Home's calendar has the filter per animal; a tap on a day
/// shows what is there or opens a new reminder on it; a tap on an activity opens
/// it. The same on the month page.

final _today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
DateTime _in(int days) => DateTime(_today.year, _today.month, _today.day + days);

PetProfile _pet(String name) => PetProfile(
      id: 'tap-$name',
      name: name,
      species: 'Gatto',
      breed: '',
      birthDateLabel: '',
      sex: 'Sconosciuto',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: name[0],
      accentColor: Colors.white,
      identityColor: Colors.brown,
    );

final _lilla = _pet('Lilla');
final _ciuffo = _pet('Ciuffo');

ReminderEntry _reminder(String title, PetProfile pet, DateTime day) => ReminderEntry(
      id: 'tap-$title',
      petName: pet.name,
      petId: pet.id,
      title: title,
      kind: EventKind.spot,
      dueAt: day,
      allDay: true,
    );

final _reminders = [
  _reminder('Spazzolata', _lilla, _today),
  _reminder('Pesata', _ciuffo, _today),
  _reminder('Vaccino', _lilla, _in(2)),
];

/// Four days from tomorrow.
final _course = ReminderEntry(
  id: 'tap-Sciroppo',
  petName: _lilla.name,
  petId: _lilla.id,
  title: 'Sciroppo',
  kind: EventKind.course,
  dueAt: _in(1),
  allDay: true,
  courseDurationDays: 4,
);


class _Reminders extends RemindersRepository {
  _Reminders(this.reminders);

  final List<ReminderEntry> reminders;

  @override
  Future<List<ReminderEntry>> loadActiveReminders() async => reminders;
}

class _NoNews implements PetNewsRepository {
  @override
  Future<List<PetNewsItem>> fetchForSpecies(String species, {int limit = 2}) async => const [];
}

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

/// Never settles: the app's loader turns for ever.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

void _seedPets(List<PetProfile> pets) {
  final store = PetDemoStore.instance;
  store.debugOwnerId = () => 'owner';
  store.debugFetchRows = (_) async => [for (final pet in pets) store.petToRow(pet, 'owner')];
}

Finder _chip(DateTime day) => find.byWidgetPredicate((w) => w is HomeDayChip && w.day == day);
Finder _pill(String name) =>
    find.descendant(of: find.byType(PetFilterBar), matching: find.text(name));
int _marks(WidgetTester tester, DateTime day) =>
    tester.widget<HomeDayChip>(_chip(day)).shown.markers.length;

/// The new-reminder page is open, for [pet], on [day].
void _expectForm(WidgetTester tester, PetProfile pet, DateTime day) {
  final page = tester.widget<ReminderCreatePage>(find.byType(ReminderCreatePage));
  expect(page.petId, pet.id);
  expect(find.widgetWithText(TextFormField, formatDateForInput(day)), findsOneWidget);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLocaleHolder.current = const Locale('it');
    PetDemoStore.instance.reset();
  });
  tearDown(() {
    PetDemoStore.instance
      ..debugOwnerId = null
      ..debugFetchRows = null
      ..reset();
  });

  void tall(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 2400);
    addTearDown(tester.view.reset);
  }

  group('Home', () {
    Future<void> pumpHome(WidgetTester tester, List<PetProfile> pets,
        {List<ReminderEntry>? reminders, int hour = 12}) async {
      tall(tester);
      _seedPets(pets);
      // The days ahead are there on a Saturday too.
      await LayoutSettingsStore.instance.update(const LayoutSettings(weeksShown: 2));
      await tester.pumpWidget(_app(Scaffold(
        body: HomeDashboardPage(
          petNewsRepository: _NoNews(),
          remindersRepository: _Reminders(reminders ?? _reminders),
          noticeGate: (_) async => true,
          clock: () => DateTime(_today.year, _today.month, _today.day, hour, 30),
        ),
      )));
      await _settle(tester);
    }

    testWidgets('one animal: no filter', (tester) async {
      await pumpHome(tester, [_lilla]);
      expect(find.byType(HomeDayChip), findsWidgets);
      expect(find.byType(PetFilterBar), findsNothing);
    });

    testWidgets('two animals: the filter leaves the activities of one, and «Tutti» all of them',
        (tester) async {
      await pumpHome(tester, [_lilla, _ciuffo]);
      Finder inPanel(String title) => find.descendant(
          of: find.byKey(const ValueKey('home-today')), matching: find.text(title));
      expect(_marks(tester, _today), 2);
      expect(_marks(tester, _in(2)), 1);

      await _tap(tester, _pill('Ciuffo'));
      expect(_marks(tester, _today), 1);
      expect(_marks(tester, _in(2)), 0);
      expect(inPanel('Pesata'), findsOneWidget);
      expect(inPanel('Spazzolata'), findsNothing);

      await _tap(tester, _pill('Tutti'));
      expect(_marks(tester, _today), 2);
      expect(inPanel('Spazzolata'), findsOneWidget);
    });

    testWidgets('an empty day opens the new reminder on that day, for the filtered animal',
        (tester) async {
      await pumpHome(tester, [_lilla, _ciuffo]);
      await _tap(tester, _pill('Ciuffo'));
      // Lilla has something that day, Ciuffo does not.
      await _tap(tester, _chip(_in(2)));
      _expectForm(tester, _ciuffo, _in(2));
    });

    testWidgets('an empty day with no filter asks which animal', (tester) async {
      await pumpHome(tester, [_lilla, _ciuffo]);
      await _tap(tester, _chip(_in(1)));
      expect(find.byType(ReminderCreatePage), findsNothing);
      await tester.tap(find.text('Lilla').last);
      await _settle(tester);
      _expectForm(tester, _lilla, _in(1));
    });

    testWidgets('a day with activities opens them, with the same filter', (tester) async {
      await pumpHome(tester, [_lilla, _ciuffo]);
      await _tap(tester, _pill('Lilla'));
      await _tap(tester, _chip(_in(2)));
      final page = tester.widget<RemindersListPage>(find.byType(RemindersListPage));
      expect(page.initialDay, _in(2));
      expect(page.initialPetId, _lilla.id);
      expect(find.byType(ReminderCreatePage), findsNothing);
    });

    testWidgets('a day in the middle of a course is not empty', (tester) async {
      await pumpHome(tester, [_lilla], reminders: [_course]);
      await _tap(tester, _chip(_in(3)));
      expect(find.byType(RemindersListPage), findsOneWidget);
      expect(find.byType(ReminderCreatePage), findsNothing);
    });

    testWidgets('an all-day one of today shows no hour, and is not late in the evening',
        (tester) async {
      for (final hour in [7, 19]) {
        await pumpHome(tester, [_lilla], reminders: [_reminders.first], hour: hour);
        expect(find.text('Spazzolata'), findsOneWidget);
        expect(find.text('PROSSIMO · IN GIORNATA'), findsOneWidget, reason: '$hour');
        expect(find.textContaining(RegExp(r'\d\d:\d\d')), findsNothing, reason: '$hour');
        expect(find.textContaining('In ritardo', findRichText: true), findsNothing,
            reason: '$hour');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('its page shows the day and no hour', (tester) async {
      tall(tester);
      await tester.pumpWidget(_app(ReminderDetailPage(reminder: _reminders.last)));
      await _settle(tester);
      expect(find.text('Vaccino'), findsWidgets);
      expect(find.textContaining(RegExp(r'\d\d:\d\d')), findsNothing);
    });

    testWidgets('a tap on an activity opens it', (tester) async {
      await pumpHome(tester, [_lilla, _ciuffo]);
      final row = find.byKey(const ValueKey('home-now-title'));
      await _tap(tester, row);
      expect(tester.widget<ReminderDetailPage>(find.byType(ReminderDetailPage)).reminder?.id,
          'tap-Spazzolata');
    });
  });

  group('the month page', () {
    // A month ahead with nothing else in it, whatever day the test runs.
    final month = DateTime(_today.year + 1, _today.month == 5 ? 6 : 5);
    final busy = DateTime(month.year, month.month, 14);
    final empty = DateTime(month.year, month.month, 20);

    Future<void> pumpMonth(WidgetTester tester, List<PetProfile> pets,
        {DateTime? day, String? petId}) async {
      tall(tester);
      _seedPets(pets);
      final repository = RemindersRepository();
      await tester.runAsync(() async {
        await PetDemoStore.instance.ensureHydrated();
        await repository.saveReminder(_reminder('Controllo', _lilla, busy));
      });
      await tester
          .pumpWidget(_app(RemindersListPage(initialDay: day ?? busy, initialPetId: petId)));
      await _settle(tester);
    }

    Finder cell(DateTime day) => find.text('${day.day}').first;

    testWidgets('a day with activities shows them, without a time, and «Aggiungi» for that day',
        (tester) async {
      await pumpMonth(tester, [_lilla]);
      expect(find.byType(PetFilterBar), findsNothing);
      expect(find.text(formatAppWeekdayDayMonth(busy).toUpperCase()), findsOneWidget);
      expect(find.text('Controllo'), findsOneWidget);
      expect(find.textContaining('00:00'), findsNothing);
      expect(find.textContaining('09:00'), findsNothing);

      await _tap(tester, find.byKey(const ValueKey('reminders-day-add')));
      _expectForm(tester, _lilla, busy);
    });

    testWidgets('a tap on an empty day opens the new reminder on it, for the filtered animal',
        (tester) async {
      await pumpMonth(tester, [_lilla, _ciuffo], petId: _ciuffo.id);
      expect(find.text('Controllo'), findsNothing); // Lilla's
      await _tap(tester, cell(empty));
      _expectForm(tester, _ciuffo, empty);
    });

    testWidgets('a tap on a day with activities selects it, a tap on one of them opens it',
        (tester) async {
      await pumpMonth(tester, [_lilla, _ciuffo], day: empty);
      expect(find.text('Controllo'), findsNothing);
      await _tap(tester, cell(busy));
      expect(find.byType(ReminderCreatePage), findsNothing);
      await _tap(tester, find.text('Controllo'));
      expect(find.byType(ReminderDetailPage), findsOneWidget);
    });

    testWidgets('a repeating one is on all its days of the month, a course on all of its own',
        (tester) async {
      final handle = tester.ensureSemantics();
      final first = DateTime(month.year, month.month, 3);
      await tester.runAsync(() async {
        await RemindersRepository().saveReminder(ReminderEntry(
          id: 'tap-weekly',
          petName: _lilla.name,
          petId: _lilla.id,
          title: 'Pesata',
          kind: EventKind.recurring,
          dueAt: first,
          allDay: true,
          intervalUnit: IntervalUnit.days,
          intervalValue: 7,
        ));
        await RemindersRepository().saveReminder(ReminderEntry(
          id: 'tap-course',
          petName: _lilla.name,
          petId: _lilla.id,
          title: 'Gocce',
          kind: EventKind.course,
          dueAt: DateTime(month.year, month.month, 11),
          allDay: true,
          courseDurationDays: 3,
        ));
      });
      await pumpMonth(tester, [_lilla], day: empty, petId: _lilla.id);
      for (final day in [3, 10, 17, 24]) {
        expect(find.bySemanticsLabel('$day, 1 promemoria: Ricorrente Lilla'), findsOneWidget);
      }
      for (final day in [11, 12, 13]) {
        expect(find.bySemanticsLabel('$day, 1 promemoria: Ciclo Lilla'), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('reminder-kinds')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('another month leaves the day of the one before; back in this one, today',
        (tester) async {
      await pumpMonth(tester, [_lilla], day: _today);
      final todayAdd = find.byKey(const ValueKey('reminders-day-add'));
      expect(todayAdd, findsOneWidget);
      await _tap(tester, find.byIcon(Icons.chevron_right_rounded));
      expect(find.text('Oggi'.toUpperCase()), findsNothing);
      expect(todayAdd, findsNothing);
      await _tap(tester, find.byIcon(Icons.chevron_left_rounded));
      expect(todayAdd, findsOneWidget);
    });

    testWidgets('what is to be done has the empty circle of Home, not a tick', (tester) async {
      await pumpMonth(tester, [_lilla]);
      expect(tester.widget<ReminderDoneMark>(find.byType(ReminderDoneMark)).done, isFalse);
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      expect(find.byIcon(Icons.check_circle_outline), findsNothing);
    });

    testWidgets('each kind has its filter', (tester) async {
      await tester.runAsync(() => RemindersRepository().saveReminder(ReminderEntry(
            id: 'tap-filter',
            petName: _lilla.name,
            petId: _lilla.id,
            title: 'Bagnetto',
            kind: EventKind.recurring,
            dueAt: busy,
            allDay: true,
            intervalUnit: IntervalUnit.months,
            intervalValue: 1,
          )));
      addTearDown(() => RemindersRepository().deleteReminder('tap-filter'));
      await pumpMonth(tester, [_lilla]);
      expect(find.text('Controllo'), findsOneWidget);
      expect(find.text('Bagnetto'), findsOneWidget);
      await _tap(tester, find.text('Ricorrenti'));
      expect(find.text('Controllo'), findsNothing);
      expect(find.text('Bagnetto'), findsOneWidget);
      await _tap(tester, find.text('Eventi'));
      expect(find.text('Controllo'), findsOneWidget);
      expect(find.text('Bagnetto'), findsNothing);
    });

    testWidgets('on a phone 320 wide with a text twice as large no title is broken in a word',
        (tester) async {
      await loadBundledAppFonts();
      await tester.runAsync(() => RemindersRepository()
          .saveReminder(_reminder('Antiparassitario', _lilla, busy)));
      addTearDown(() => RemindersRepository().deleteReminder('tap-Antiparassitario'));
      tall(tester);
      tester.view.physicalSize = const Size(320, 700);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      _seedPets([_lilla]);
      await tester.runAsync(PetDemoStore.instance.ensureHydrated);
      await tester.pumpWidget(_app(RemindersListPage(initialDay: busy)));
      await _settle(tester);
      expect(tester.takeException(), isNull);

      Future<void> expectWhole(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.pump();
        final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: find.text(text), matching: find.byType(RichText)));
        expect(paragraph.getMaxIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(paragraph.constraints.maxWidth),
            reason: text);
      }

      await expectWhole('Antiparassitario');

      // The button under them can be scrolled to, whole.
      final add = find.byKey(const ValueKey('reminders-day-add'));
      await tester.scrollUntilVisible(add, 200,
          scrollable: find.byType(Scrollable).first);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await _settle(tester);
      expect(tester.getRect(add).bottom, lessThanOrEqualTo(700));

      // The list: its title and the choice «Lista / Calendario» too.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(const RemindersListPage()));
      await _settle(tester);
      await expectWhole('Calendario');
    });

    testWidgets('an empty day already gone only says so', (tester) async {
      final gone = DateTime(_today.year - 1, month.month, 20);
      await pumpMonth(tester, [_lilla], day: DateTime(gone.year, gone.month, 14));
      await _tap(tester, cell(gone));
      expect(find.byType(ReminderCreatePage), findsNothing);
      expect(find.text(formatAppWeekdayDayMonth(gone).toUpperCase()), findsOneWidget);
      expect(find.text('Giornata libera'), findsOneWidget);
      expect(find.byKey(const ValueKey('reminders-day-add')), findsNothing);
    });
  });
}
