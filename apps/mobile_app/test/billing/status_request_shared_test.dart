import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vet_app_mobile/features/billing/data/subscription_remote_data_source.dart';
import 'package:vet_app_mobile/features/billing/domain/billing_models.dart';

// At start-up the shell, the access gate and the plan store ask for the plan at
// the same moment: the app's own instances share one request in flight.
const _ok =
    '{"subscription":{"trial_ends_at":"2026-01-01T00:00:00Z","plan":"pro"},'
    '"is_developer":false,"has_access":true}';

void main() {
  setUp(HttpSubscriptionRemoteDataSource.clearSharedReads);

  test('three status reads at the same moment make one call', () async {
    var calls = 0;
    final gate = Completer<void>();
    await http.runWithClient(
      () async {
        final reads = [
          for (var i = 0; i < 3; i++)
            HttpSubscriptionRemoteDataSource().fetchStatus(),
        ];
        gate.complete();
        await Future.wait(reads);
      },
      () => MockClient((request) async {
        calls++;
        await gate.future;
        return http.Response('{}', 503);
      }),
    );
    expect(calls, 1);
  });

  test('a read after the first one finished makes a new call', () async {
    var calls = 0;
    await http.runWithClient(
      () async {
        await HttpSubscriptionRemoteDataSource().fetchStatus();
        await HttpSubscriptionRemoteDataSource().fetchStatus();
      },
      () => MockClient((request) async {
        calls++;
        return http.Response('{}', 503);
      }),
    );
    expect(calls, 2);
  });

  test('an injected client is never shared', () async {
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      return http.Response('{}', 503);
    });
    await Future.wait([
      HttpSubscriptionRemoteDataSource(client: client).fetchStatus(),
      HttpSubscriptionRemoteDataSource(client: client).fetchStatus(),
    ]);
    expect(calls, 2);
  });

  test('a read just answered is reused by the next asker (gate, then shell)',
      () async {
    var calls = 0;
    await http.runWithClient(
      () async {
        final first = await HttpSubscriptionRemoteDataSource().fetchStatus();
        final second = await HttpSubscriptionRemoteDataSource().fetchStatus();
        expect(first.isSuccess && second.isSuccess, isTrue);
      },
      () => MockClient((request) async {
        calls++;
        return http.Response(_ok, 200);
      }),
    );
    expect(calls, 1);
  });

  test('selecting a plan reads again and the next asker gets that read',
      () async {
    final paths = <String>[];
    await http.runWithClient(
      () async {
        await HttpSubscriptionRemoteDataSource().fetchStatus();
        await HttpSubscriptionRemoteDataSource().selectPlan(PlanTier.pro);
        await HttpSubscriptionRemoteDataSource().fetchStatus();
      },
      () => MockClient((request) async {
        paths.add(request.url.path);
        return http.Response(_ok, 200);
      }),
    );
    expect(paths, [
      '/subscription/status',
      '/subscription/select-plan',
      '/subscription/status'
    ]);
  });
}
