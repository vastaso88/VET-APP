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
import 'package:vet_app_mobile/l10n/date_formats.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/formatters/date_input_formatter.dart';

import '../design_system/real_fonts.dart';

/// The owner, 24/12: the calendar has the filter per animal; a tap on a day shows
/// what is there or opens a new reminder on it; a tap on an activity opens it. 25/12:
/// only the calendar, never a list; it turns with a swipe; the filters are at the
/// bottom.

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

Finder _pill(String name) =>
    find.descendant(of: find.byType(PetFilterBar), matching: find.text(name));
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
        {DateTime? day, PetProfile? only}) async {
      tall(tester);
      _seedPets(pets);
      final repository = RemindersRepository();
      await tester.runAsync(() async {
        await PetDemoStore.instance.ensureHydrated();
        await repository.saveReminder(_reminder('Controllo', _lilla, busy));
      });
      await tester.pumpWidget(_app(RemindersCalendarPage(initialDay: day ?? busy)));
      await _settle(tester);
      if (only != null) await _tap(tester, _pill(only.name));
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
      await pumpMonth(tester, [_lilla, _ciuffo], only: _ciuffo);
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
      await pumpMonth(tester, [_lilla, _ciuffo], day: empty, only: _lilla);
      for (final day in [3, 10, 17, 24]) {
        expect(find.bySemanticsLabel('$day, 1 promemoria: Ricorrente Lilla'), findsOneWidget);
      }
      for (final day in [11, 12, 13]) {
        expect(find.bySemanticsLabel('$day, 1 promemoria: Ciclo Lilla'), findsOneWidget);
      }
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

    testWidgets('a swipe turns the month, both ways, as the arrows do', (tester) async {
      await pumpMonth(tester, [_lilla], day: _today);
      String title() => tester
          .widget<Text>(find.textContaining(RegExp(r'^\p{L}+ \d{4}$', unicode: true)))
          .data!;
      String of(int months) {
        final day = DateTime(_today.year, _today.month + months);
        final name = appLongMonths()[day.month - 1];
        return '${name[0].toUpperCase()}${name.substring(1)} ${day.year}';
      }

      final months = find.byKey(const ValueKey('reminders-months'));
      expect(title(), of(0));
      await tester.fling(months, const Offset(-250, 0), 1200);
      await _settle(tester);
      expect(title(), of(1));
      expect(find.byKey(const ValueKey('reminders-day')), findsNothing);
      await _tap(tester, find.byIcon(Icons.chevron_right_rounded));
      expect(title(), of(2));
      // Every week of the month, whole, whether it has four, five or six.
      final sheet = tester.getRect(months);
      final last = tester.getRect(find.byType(MonthDayCell).last);
      expect(last.bottom, closeTo(sheet.bottom, 0.5));

      await tester.fling(months, const Offset(250, 0), 1200);
      await _settle(tester);
      await tester.fling(months, const Offset(250, 0), 1200);
      await _settle(tester);
      expect(title(), of(0));
      expect(find.text('OGGI'), findsOneWidget);
    });

    testWidgets('no list: the calendar alone, with the filters at the bottom', (tester) async {
      await pumpMonth(tester, [_lilla, _ciuffo]);
      expect(find.text('Lista'), findsNothing);
      final filters = tester.getRect(find.byKey(const ValueKey('reminders-filters')));
      expect(filters.bottom, greaterThan(2400 - 40));
      expect(find.byType(CustomScrollView).evaluate().single.size!.height,
          lessThanOrEqualTo(filters.top));
    });

    testWidgets('what is late is under today, and says so', (tester) async {
      final late = _reminder('Vermifugo', _lilla, _in(-3));
      await tester.runAsync(() => RemindersRepository().saveReminder(late));
      addTearDown(() => RemindersRepository().deleteReminder(late.id));
      await pumpMonth(tester, [_lilla], day: _today);
      expect(find.text('Vermifugo'), findsOneWidget);
      expect(find.textContaining('In ritardo'), findsOneWidget);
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
      await tester.pumpWidget(_app(RemindersCalendarPage(initialDay: busy)));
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

      // The title of the page too.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(const RemindersCalendarPage()));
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
