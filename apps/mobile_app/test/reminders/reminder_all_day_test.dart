import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthClientOptions, SupabaseClient;

import 'package:vet_app_mobile/features/auth/data/auth_repository_factory.dart';
import 'package:vet_app_mobile/features/home/application/home_today.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_plan.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_time_zone.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_completion.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_presentation.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/auth/auth.dart';

/// A reminder may have no time («Tutto il giorno», 24/12): from the phone to the
/// database and back, and everywhere a time is written.

/// The `reminders` table as the server answers: a timestamptz comes back in UTC,
/// a column it does not have is refused.
class _Table {
  _Table({this.hasAllDay = true});

  final bool hasAllDay;
  final rows = <String, Map<String, dynamic>>{};
  int writes = 0;

  late final client = SupabaseClient(
    'http://localhost:1',
    'test-key',
    httpClient: MockClient(_answer),
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );

  Future<http.Response> _answer(http.Request request) async {
    http.Response json(Object body, int status) => http.Response(jsonEncode(body), status,
        headers: {'content-type': 'application/json; charset=utf-8'}, request: request);

    if (request.method == 'GET') return json(rows.values.toList(), 200);
    writes++;
    final body = jsonDecode(request.body);
    final row = Map<String, dynamic>.from((body is List ? body.single : body) as Map);
    if (!hasAllDay && row.containsKey('all_day')) {
      return json({
        'code': 'PGRST204',
        'message': "Could not find the 'all_day' column of 'reminders' in the schema cache",
      }, 400);
    }
    row['due_at'] = '${(row['due_at'] as String).split('.').first}+00:00';
    rows[row['id'] as String] = {...?rows[row['id']], ...row};
    return json([row], 201);
  }
}

/// A fresh sign-in reads the table again.
var _account = 0;
Future<void> _signIn() async {
  final email = 'allday${_account++}@example.com';
  final auth = const AuthRepositoryFactory().create();
  await auth.signUpWithPassword(
      AuthSignUpRequest(email: email, password: 'Prova-1234!'));
  await auth.signInWithPassword(
      AuthEmailPasswordCredentials(email: email, password: 'Prova-1234!'));
}

ReminderEntry _entry(DateTime dueAt,
        {bool? allDay, EventKind kind = EventKind.spot, int? every, int? times}) =>
    ReminderEntry(
      id: 'r1',
      petName: 'Moka',
      petId: 'pet-1',
      title: 'Toelettatura',
      kind: kind,
      dueAt: dueAt,
      allDay: allDay,
      intervalUnit: every == null ? null : IntervalUnit.days,
      intervalValue: every,
      recurrenceEnd: times == null ? null : RecurrenceEnd.afterOccurrences,
      occurrenceCount: times,
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLocaleHolder.current = const Locale('it');
  });

  group('saved and read back', () {
    Future<ReminderEntry> roundTrip(_Table table, ReminderEntry entry) async {
      await _signIn();
      final repository = RemindersRepository(client: table.client);
      await repository.saveReminder(entry);
      await _signIn(); // nothing kept: what follows comes from the table
      return (await repository.loadReminders()).single;
    }

    test('without a time', () async {
      final table = _Table();
      final read = await roundTrip(table, _entry(DateTime(2026, 12, 25), allDay: true));

      expect(table.rows['r1']!['all_day'], isTrue);
      expect(table.rows['r1']!['due_date'], '2026-12-25');
      expect(table.rows['r1']!['due_at'], '2026-12-25T00:00:00+00:00');
      expect(read.isAllDay, isTrue);
      expect(read.dueAt, DateTime(2026, 12, 25));
    });

    test('with a time, midnight included', () async {
      for (final at in [DateTime(2026, 12, 25, 15, 30), DateTime(2026, 12, 25)]) {
        final read = await roundTrip(_Table(), _entry(at, allDay: false));
        expect(read.isAllDay, isFalse);
        expect(read.dueAt, at);
      }
    });

    test('on a database without the column: saved, and still all day', () async {
      final table = _Table(hasAllDay: false);
      final read = await roundTrip(table, _entry(DateTime(2026, 12, 25), allDay: true));

      expect(table.writes, 2);
      expect(table.rows['r1']!.containsKey('all_day'), isFalse);
      expect(read.isAllDay, isTrue);
      expect(read.dueAt, DateTime(2026, 12, 25));

      final timed = await roundTrip(
          _Table(hasAllDay: false), _entry(DateTime(2026, 12, 25, 9), allDay: false));
      expect(timed.isAllDay, isFalse);
      expect(timed.dueAt, DateTime(2026, 12, 25, 9));
    });

    test('an old row keeps its time; an older app that adds one is believed', () async {
      for (final (dueAt, flag, allDay) in [
        ('2026-12-25T09:00:00+00:00', null, false),
        ('2026-12-25T00:00:00+00:00', null, true),
        ('2026-12-25T10:00:00+00:00', true, false),
      ]) {
        await _signIn();
        final table = _Table()
          ..rows['old'] = {
            'id': 'old',
            'pet_name': 'Moka',
            'pet_id': 'pet-1',
            'title': 'Vaccino',
            'kind': 'spot',
            'due_at': dueAt,
            'all_day': flag,
          };
        final read = (await RemindersRepository(client: table.client).loadReminders()).single;
        expect(read.isAllDay, allDay, reason: dueAt);
        expect(read.dueAt, DateTime.parse(dueAt.split('+').first), reason: dueAt);
      }
    });
  });

  group('no time is written anywhere', () {
    final now = DateTime(2026, 12, 24, 10);
    final reminder = _entry(DateTime(2026, 12, 25), allDay: true, kind: EventKind.recurring, every: 7);

    test('list, detail, Home', () {
      final shown = ReminderPresentation.of(reminder, now: now);
      expect(shown.dateLabel, isNot(contains(':')));
      expect(homeTimeLabel(reminder), isEmpty);
      expect(homeMinuteOfDay(reminder), 0);
      expect(homeTimeLabel(_entry(DateTime(2026, 12, 25), allDay: false)), '00:00');
    });

    test('notifications: at 09:00 and the evening before, without saying an hour', () {
      for (final code in ['it', 'en', 'es', 'fr', 'de']) {
        AppLocaleHolder.current = Locale(code);
        final plan = planNotifications(
            reminders: [_entry(DateTime(2026, 12, 25), allDay: true)], pets: const [], now: now);
        expect(plan.map((n) => n.at), [DateTime(2026, 12, 24, 18), DateTime(2026, 12, 25, 9)]);
        for (final notification in plan) {
          expect('${notification.title} ${notification.body}', isNot(matches(r'\d')), reason: code);
        }
      }
      AppLocaleHolder.current = const Locale('it');
      final plan = planNotifications(
          reminders: [_entry(DateTime(2026, 12, 25), allDay: true)], pets: const [], now: now);
      expect(plan.first.body, 'Moka');
      expect(plan.last.body, 'Moka · oggi');
    });

    test('a reminder at midnight on purpose rings at midnight and says so', () {
      final plan = planNotifications(
          reminders: [_entry(DateTime(2026, 12, 25), allDay: false)], pets: const [], now: now);
      expect(plan.last.at, DateTime(2026, 12, 25));
      expect(plan.last.body, 'Moka · oggi alle 00:00');
    });
  });

  group('the day never moves', () {
    tearDown(() => setNotificationTimeZone(kFallbackNotificationTimeZone));

    test('the notification rings that day at 09:00 in the phone\'s zone, wherever it is',
        () async {
      final at = reminderTime(_entry(DateTime(2026, 12, 25), allDay: true));
      for (final (zone, utc) in [
        ('Pacific/Auckland', DateTime.utc(2026, 12, 24, 20)),
        ('Europe/Rome', DateTime.utc(2026, 12, 25, 8)),
        ('Pacific/Honolulu', DateTime.utc(2026, 12, 25, 19)),
      ]) {
        await initNotificationTimeZone(readZoneName: () async => zone);
        final instant = notificationInstant(at);
        expect(instant.toUtc(), utc, reason: zone);
        expect((instant.day, instant.hour), (25, 9), reason: zone);
      }
    });

    test('a weekly one stays on its weekday, at no hour, across both clock changes', () {
      for (final start in [DateTime(2026, 3, 22), DateTime(2026, 10, 18)]) {
        var reminder = _entry(start, allDay: true, kind: EventKind.recurring, every: 7);
        for (var week = 1; week <= 3; week++) {
          reminder = reminder.copyWith(dueAt: nextDueAfter(reminder));
          expect(reminder.dueAt, DateTime(start.year, start.month, start.day + 7 * week));
          expect(reminder.isAllDay, isTrue);
          expect(reminderActiveOnDay(reminder, reminder.dueAt), isTrue);
        }
      }
    });
  });

  test('«Fatto» on yesterday\'s all-day one leaves today\'s to do, «Fatto» on today\'s does not',
      () {
    final now = DateTime(2026, 12, 25, 10);
    final daily = _entry(DateTime(2026, 12, 24),
        allDay: true, kind: EventKind.recurring, every: 1, times: 5);

    final today = advanceReminder(daily, now);
    expect(today.dueAt, DateTime(2026, 12, 25));
    expect(today.isAllDay, isTrue);
    expect(today.occurrenceCount, 4);

    expect(advanceReminder(today, now).dueAt, DateTime(2026, 12, 26));
  });
}
