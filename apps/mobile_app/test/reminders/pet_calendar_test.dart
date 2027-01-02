import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vet_app_mobile/app/router/app_router.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/medical_records/data/medical_records_repository.dart';
import 'package:vet_app_mobile/features/medical_records/domain/pet_condition.dart';
import 'package:vet_app_mobile/features/medical_records/domain/record_category.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/reminders/application/pet_calendar.dart';
import 'package:vet_app_mobile/features/reminders/application/reminder_completion_service.dart';
import 'package:vet_app_mobile/features/reminders/data/done_events_repository.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/done_event.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/month_calendar.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

/// The owner, 30/12: under the reminders of each animal its own calendar, with what is to
/// come and everything that was done, and a note on each to add, change or take away.

/// With a folder in PET_CALENDAR_PHOTOS the page is photographed.
final _folder = Platform.environment['PET_CALENDAR_PHOTOS'] ?? '';

final _now = DateTime.now();
final _today = DateTime(_now.year, _now.month, _now.day);
DateTime _day(int from) => DateTime(_now.year, _now.month, _now.day + from);

const _luna = PetProfile(
  id: 'cal-luna',
  name: 'Luna',
  species: 'Cane',
  breed: 'Barboncino',
  birthDateLabel: '',
  sex: 'Femmina',
  weightLabel: '',
  medicalNote: '',
  healthBadge: '',
  nextVisitLabel: '',
  avatarEmoji: 'L',
  accentColor: Colors.white,
  identityColor: Colors.brown,
);

ReminderEntry _bath({bool done = false, DateTime? due, EventKind kind = EventKind.spot}) =>
    ReminderEntry(
      id: 'bath',
      petName: _luna.name,
      petId: _luna.id,
      title: 'Bagno',
      kind: kind,
      dueAt: due ?? _today,
      allDay: true,
      intervalUnit: kind == EventKind.recurring ? IntervalUnit.days : null,
      intervalValue: kind == EventKind.recurring ? 7 : null,
      isDone: done,
      category: ReminderCategory.grooming,
    );

MedicalRecordEntry _record(String id, String title, DateTime day,
        {String petId = 'cal-luna', String notes = ''}) =>
    MedicalRecordEntry(
      id: id,
      petName: 'Luna',
      petId: petId,
      title: title,
      subtitle: '',
      meta: '',
      badge: '',
      detailSource: '',
      createdAt: '',
      timeline: const [],
      category: RecordCategory.visit,
      eventDate: day,
      notes: notes,
    );

PetCalendar _calendar({
  List<ReminderEntry> reminders = const [],
  List<AnsweredOccurrence> answers = const [],
  List<MedicalRecordEntry> records = const [],
  List<PetConditionEntry> conditions = const [],
  List<DoneEvent> events = const [],
}) =>
    PetCalendar.of(
      pet: _luna,
      reminders: reminders,
      now: _now,
      answers: answers,
      records: records,
      conditions: conditions,
      events: events,
    );

List<String> _on(PetCalendar calendar, DateTime day) => [
      for (final entry in calendar.entries)
        if (reminderActiveOnDay(entry, day))
          '${calendar.past(entry, day).title}${calendar.doneOn(entry, day) ? ' ✓' : ''}',
    ];

DoneEvent _event(ReminderEntry reminder, {DateTime? on, String notes = ''}) =>
    DoneEvent.of(reminder, petId: _luna.id, doneAt: _now, on: on, notes: notes);

void main() {
  setUpAll(() => initializeDateFormatting('it'));
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ReminderAnswersStore.instance.debugReset();
    await DoneEventsRepository.clear();
  });

  group('each thing is there once', () {
    test('done, ticked on this phone and on the account', () {
      final calendar = _calendar(
        reminders: [_bath(done: true)],
        answers: [
          AnsweredOccurrence(reminderId: 'bath', dueAt: _today, at: _now, done: true),
        ],
        events: [_event(_bath(), notes: 'con lo shampoo nuovo')],
      );
      expect(_on(calendar, _today), ['Bagno ✓']);
      expect(calendar.past(calendar.entries.single, _today).notes, 'con lo shampoo nuovo');
    });

    test('a repeating one done from another phone, and the next still to do', () {
      final next = _bath(kind: EventKind.recurring, due: _day(4));
      final calendar = _calendar(
        reminders: [next],
        events: [_event(next, on: _day(-3), notes: 'bene')],
      );
      expect(_on(calendar, _day(-3)), ['Bagno ✓']);
      expect(_on(calendar, _day(4)), ['Bagno']);
      final done = calendar.entries.firstWhere((entry) => entry.isDone);
      expect(calendar.past(done, _day(-3)).notes, 'bene');
    });

    test('a visit: the reminder and its entry in the history are one', () {
      final visit = ReminderEntry(
        id: 'visit',
        petName: 'Luna',
        petId: _luna.id,
        title: 'Visita',
        kind: EventKind.spot,
        dueAt: _today,
        isDone: true,
        category: ReminderCategory.visit,
      );
      final id = 'reminder-visit-${DoneEvent.idFor('x', _today).split('-').last}';
      final calendar =
          _calendar(reminders: [visit], records: [_record(id, 'Visita', _today, notes: 'ok')]);
      expect(_on(calendar, _today), ['Visita ✓']);
      expect(calendar.past(calendar.entries.single, _today).record?.id, id);
    });

    test('a course is one bar, whatever is recorded of its days', () {
      final course = ReminderEntry(
        id: 'cure',
        petName: 'Luna',
        petId: _luna.id,
        title: 'Gocce',
        kind: EventKind.course,
        dueAt: _day(-2),
        courseDurationDays: 5,
        doseTimes: const ['08:00', '20:00'],
        category: ReminderCategory.other,
      );
      final calendar = _calendar(
        reminders: [course],
        answers: [
          AnsweredOccurrence(
              reminderId: 'cure',
              dueAt: _day(-2),
              at: _day(-1).add(const Duration(hours: 9)),
              done: true),
        ],
        events: [_event(course, on: _day(-1))],
      );
      expect(calendar.entries, hasLength(1));
      // One dose of two: the day is not done yet.
      expect(_on(calendar, _day(-1)), ['Gocce']);
    });
  });

  group('the past stays', () {
    test('when its reminder was deleted', () {
      final calendar = _calendar(events: [_event(_bath(), on: _day(-5))]);
      expect(_on(calendar, _day(-5)), ['Bagno ✓']);
    });

    test('what was written by hand in the history, and the illnesses', () {
      final calendar = _calendar(
        records: [_record('by-hand', 'Ecografia', _day(-2))],
        conditions: [
          PetConditionEntry(id: 'c', petId: _luna.id, name: 'Otite', startedOn: _day(-6)),
        ],
      );
      expect(_on(calendar, _day(-2)), ['Ecografia ✓']);
      expect(_on(calendar, _day(-6)), ['Otite ✓']);
    });
  });

  test('nothing of another animal, and nothing opened again', () {
    final other = _record('other', 'Visita di un altro', _day(-1), petId: 'someone-else');
    final undone = DoneEvent(
      id: DoneEvent.idFor('bath', _today),
      petId: _luna.id,
      reminderId: 'bath',
      title: 'Bagno',
      kind: EventKind.spot,
      dueOn: _today,
      notes: 'aspetta',
    );
    final calendar = _calendar(reminders: [_bath()], records: [other], events: [undone]);
    expect(_on(calendar, _day(-1)), isEmpty);
    expect(_on(calendar, _today), ['Bagno']);
  });

  group('«Fatto»', () {
    final reminders = RemindersRepository();
    final events = DoneEventsRepository();
    final service = ReminderCompletionService();
    Future<List<String>> done() async => [
          for (final event in await events.load(petId: _luna.id))
            if (event.isDone) '${event.title}: ${event.notes}',
        ];

    test('leaves the event with its note; «Annulla» takes both away', () async {
      await reminders.saveReminder(_bath());
      await service.confirmDone(_bath(),
          category: ReminderCategory.grooming, eventDate: _today, notes: ' profumata ');
      expect(await done(), ['Bagno: profumata']);
      await service.undo(_bath());
      expect(await events.load(), isEmpty);
    });

    test('«Segna da fare» hides it, and its note is there when it is done again', () async {
      await reminders.saveReminder(_bath());
      Future<void> tick() => service.confirmDone(_bath(),
          category: ReminderCategory.grooming, eventDate: _today);
      await tick();
      await events.saveNotes((await events.load()).single, 'tagliate le unghie');
      await service.reopen(_bath(done: true));
      expect(await done(), isEmpty);
      await tick();
      expect(await done(), ['Bagno: tagliate le unghie']);
    });

    test('a visit goes in the history alone', () async {
      await reminders.saveReminder(_bath());
      await service.confirmDone(_bath(),
          category: ReminderCategory.visit, eventDate: _today, notes: 'ok');
      expect(await events.load(), isEmpty);
    });
  });

  group('on the account', () {
    DoneEventsRepository over(Future<http.Response> Function(http.Request request) answer) =>
        DoneEventsRepository(
          client: SupabaseClient(
            'https://example.supabase.co',
            'test-key',
            httpClient: MockClient((request) async {
              final response = await answer(request);
              return http.Response.bytes(response.bodyBytes, response.statusCode,
                  headers: response.headers, request: request);
            }),
            authOptions: const AuthClientOptions(autoRefreshToken: false),
          ),
          ownerId: () => 'owner-a',
        );
    http.Response json(Object? body, [int status = 200]) => http.Response(jsonEncode(body), status,
        headers: const {'content-type': 'application/json; charset=utf-8'});
    http.Response missing() => json({'code': 'PGRST205', 'message': 'no such table'}, 404);

    test('before the table is there ticking works, and only a note says it failed', () async {
      final events = over((_) async => missing());
      expect(await events.load(), isEmpty);
      await events.record(_event(_bath()));
      await events.takeBack('done-bath-20261230');
      await events.fillOnce([_event(_bath())]);
      expect((await SharedPreferences.getInstance()).getString(DoneEventsRepository.filledKey),
          isNull);
      await expectLater(
          events.saveNotes(_event(_bath()), 'x'), throwsA(isA<ReminderSyncException>()));
    });

    test('a tick without a note leaves alone the one on the server; taking it away says so',
        () async {
      final bodies = <Map<String, dynamic>>[];
      final events = over((request) async {
        final body = jsonDecode(request.body);
        bodies.add((body is List ? body.single : body) as Map<String, dynamic>);
        return json(null, 201);
      });
      await events.record(_event(_bath()));
      await events.saveNotes(_event(_bath(), notes: 'x'), '');
      expect(bodies.first.containsKey('notes'), isFalse);
      expect(bodies.first['owner_id'], 'owner-a');
      expect(bodies.last.containsKey('notes'), isTrue);
      expect(bodies.last['notes'], isNull);
    });

    test('asks for the owner\'s rows only, and brings the phone\'s ones once', () async {
      final requests = <http.Request>[];
      final events = over((request) async {
        requests.add(request);
        return request.method == 'GET' ? json([]) : json(null, 201);
      });
      await events.load(petId: _luna.id);
      expect(requests.single.url.queryParameters['owner_id'], 'eq.owner-a');
      expect(requests.single.url.queryParameters['pet_id'], 'eq.${_luna.id}');
      requests.clear();
      await events.fillOnce([_event(_bath()), _event(_bath())]);
      await events.fillOnce([_event(_bath())]);
      expect(requests, hasLength(1));
      expect(jsonDecode(requests.single.body), hasLength(1));
      expect(requests.single.headers['Prefer'], contains('ignore-duplicates'));
    });
  });

  testWidgets('under the reminders: a note is written, changed and taken away', (tester) async {
    if (_folder.isNotEmpty) await loadBundledAppFonts();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1500);
    addTearDown(tester.view.reset);
    final reminders = RemindersRepository();
    await reminders.saveReminder(_bath(due: _day(1)));
    await DoneEventsRepository().record(DoneEvent(
      id: DoneEvent.idFor('gone', _today),
      petId: _luna.id,
      reminderId: 'gone',
      title: 'Taglio del pelo',
      kind: EventKind.spot,
      category: ReminderCategory.grooming,
      dueOn: _today,
      doneAt: _now,
    ));
    final screen = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: screen,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        scaffoldMessengerKey: AppRouter.scaffoldMessengerKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        home: const PetDetailPage(pet: _luna),
      ),
    ));
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
    }

    Future<void> photo(String name) async {
      if (_folder.isEmpty) return;
      await tester.runAsync(() async {
        final image = await (screen.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('$_folder/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    await settle();
    final hair = find.text('Taglio del pelo');
    expect(find.byType(MonthCalendarView), findsOneWidget);
    expect(hair, findsOneWidget);
    expect(find.text('Aggiungi una nota'), findsOneWidget);
    await photo('1_calendario');

    Future<void> write(String text) async {
      await tester.ensureVisible(hair);
      await tester.tap(hair);
      await settle();
      await tester.enterText(find.byKey(const ValueKey('past-activity-note')), text);
      await photo('2_nota');
      await tester.tap(find.text('Salva'));
      await settle();
    }

    await write('Corto per l\'estate');
    expect(find.text('Corto per l\'estate'), findsOneWidget);
    await photo('3_con_nota');
    await write('Più corto dietro');
    expect(find.text('Più corto dietro'), findsOneWidget);

    await tester.tap(hair);
    await settle();
    await tester.tap(find.text('Cancella la nota'));
    await settle();
    expect(find.text('Più corto dietro'), findsNothing);
    expect(hair, findsOneWidget, reason: 'the event stays');
    await tester.tap(find.text('Annulla'));
    await settle();
    expect(find.text('Più corto dietro'), findsOneWidget);
  });

  testWidgets('the note of a visit is the one of the history', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1500);
    addTearDown(tester.view.reset);
    final records = MedicalRecordsRepository();
    await records.saveRecord(_record('cal-visit', 'Visita di controllo', _today, notes: 'prima'));
    await tester.pumpWidget(MaterialApp(
      scaffoldMessengerKey: AppRouter.scaffoldMessengerKey,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: const PetDetailPage(pet: _luna),
    ));
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
    }

    await settle();
    await tester.tap(find.text('Visita di controllo'));
    await settle();
    expect(find.textContaining('Storico'), findsWidgets);
    await tester.enterText(find.byKey(const ValueKey('past-activity-note')), 'dopo');
    await tester.tap(find.text('Salva'));
    await settle();
    final saved = (await records.loadRecords()).firstWhere((record) => record.id == 'cal-visit');
    expect(saved.notes, 'dopo');
    expect(await DoneEventsRepository().load(), isEmpty);
  });
}
