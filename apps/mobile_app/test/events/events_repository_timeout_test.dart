import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vet_app_mobile/features/events/data/events_repository.dart';

void main() {
  // The owner waited more than a minute on Eventi (21 Dec 2026): the direct
  // read, used when the backend does not answer, had no limit of its own.
  testWidgets('the direct read gives up and says so instead of waiting forever', (tester) async {
    final silentDatabase = MockClient((_) => Completer<http.Response>().future);
    final repository = EventsRepository(
      client: SupabaseClient(
        'https://example.supabase.co',
        'test-key',
        httpClient: silentDatabase,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      ),
      // No session: the backend is skipped, as when it cannot be reached.
      tokenProvider: () => null,
    );

    EventsLoadResult? result;
    unawaited(
      repository
          .loadEvents(from: DateTime(2026, 12, 1), to: DateTime(2026, 12, 31), country: 'IT')
          .then((value) => result = value),
    );

    await tester.pump(const Duration(seconds: 9));
    expect(result, isNull);

    await tester.pump(const Duration(seconds: 2));
    expect(result, isNotNull);
    expect(result!.failed, isTrue);
    expect(result!.events, isEmpty);
  });
}
