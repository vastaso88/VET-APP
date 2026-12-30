import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthClientOptions, SupabaseClient;
import 'package:vet_app_mobile/features/auth/data/auth_repository_factory.dart';
import 'package:vet_app_mobile/features/notifications/application/arrived_notices.dart';
import 'package:vet_app_mobile/features/notifications/data/local_notifications_gateway.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/shared/auth/auth.dart';
import 'package:vet_app_mobile/shared/auth/current_user.dart';

/// The owner, 30/12: the red mark of something done stays for seconds, and the
/// activities are right only after going around the pages.

/// The table of the reminders; a read can be held.
class _Table {
  final rows = <String, Map<String, dynamic>>{};
  Completer<void>? hold;

  late final client = SupabaseClient(
    'http://localhost:1',
    'test-key',
    httpClient: MockClient(_answer),
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );

  Future<http.Response> _answer(http.Request request) async {
    http.Response json(Object body, int status) => http.Response(jsonEncode(body), status,
        headers: {'content-type': 'application/json; charset=utf-8'}, request: request);
    if (request.method == 'GET') {
      // The answer is what the table held when it was asked.
      final asked = jsonEncode(rows.values.toList());
      await hold?.future;
      return json(jsonDecode(asked) as Object, 200);
    }
    if (request.method == 'DELETE') return json(const <Object>[], 200);
    final body = jsonDecode(request.body);
    final row = Map<String, dynamic>.from((body is List ? body.single : body) as Map);
    rows[row['id'] as String] = row;
    return json([row], 201);
  }
}

class _BusyPhone extends NoopNotificationsGateway {
  final answers = Completer<List<ShownNotice>>();

  @override
  Future<List<ShownNotice>> shown() => answers.future;
}

var _account = 0;
Future<String> _signIn() async {
  final email = 'copia${_account++}@example.com';
  final auth = const AuthRepositoryFactory().create();
  await auth.signUpWithPassword(AuthSignUpRequest(email: email, password: 'Prova-1234!'));
  await auth.signInWithPassword(
      AuthEmailPasswordCredentials(email: email, password: 'Prova-1234!'));
  return CurrentUser.get()!.id;
}

ReminderEntry _entry({bool isDone = false}) => ReminderEntry(
      id: 'r1',
      petName: 'Thor',
      petId: 'thor',
      title: 'Antiparassitario',
      kind: EventKind.spot,
      dueAt: DateTime(2026, 12, 28),
      allDay: true,
      isDone: isDone,
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ReminderAnswersStore.instance.debugReset();
  });

  test('the next run starts from what was done, not from what the server said before', () async {
    final owner = await _signIn();
    final table = _Table();
    final repository = RemindersRepository(client: table.client);
    await repository.loadReminders();
    await repository.saveReminder(_entry());
    await repository.saveReminder(_entry(isDone: true));
    await pumpEventQueue();

    final copy = (await SharedPreferences.getInstance()).getString('vet_app.cache.reminders.$owner');
    final row = (jsonDecode(copy!) as List).single as Map<String, dynamic>;
    expect((row['is_done'], row['all_day'], row['pet_id']), (true, true, 'thor'));

    await repository.deleteReminder('r1');
    await pumpEventQueue();
    expect((await SharedPreferences.getInstance()).getString('vet_app.cache.reminders.$owner'), '[]');
  });

  test('done while the server is being read, it stays done when the old answer lands', () async {
    final table = _Table();
    await _signIn();
    final repository = RemindersRepository(client: table.client);
    await repository.loadReminders();
    await repository.saveReminder(_entry());

    await _signIn(); // the list is read again
    table.hold = Completer<void>();
    final reading = repository.ensureHydrated();
    await pumpEventQueue();
    await repository.saveReminder(_entry(isDone: true));
    table.hold!.complete();
    await reading;
    expect((await repository.loadReminders()).single.isDone, isTrue);
  });

  test('the mark goes at once, with the phone still busy', () async {
    await _signIn();
    final repository = RemindersRepository(client: _Table().client);
    await repository.loadReminders();
    await repository.saveReminder(_entry());
    final notices = ArrivedNotices.instance;
    addTearDown(notices.clear);
    notices.debugGateway = _BusyPhone();
    notices.debugShow({const ArrivedNotice(reminderId: 'r1')});

    await repository.saveReminder(_entry(isDone: true));
    unawaited(notices.refresh());
    await pumpEventQueue();
    // Not all of them: a sample course has a dose at 8, that waits from then on.
    expect(notices.about('r1'), 0);
  });
}
