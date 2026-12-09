import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/account/data/account_deletion_remote_data_source.dart';
import 'package:vet_app_mobile/features/account/presentation/pages/delete_account_page.dart';
import 'package:vet_app_mobile/features/age/data/age_store.dart';
import 'package:vet_app_mobile/l10n/date_formats.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/l10n/regional_defaults.dart';
import 'package:vet_app_mobile/shared/errors/app_network_error.dart';
import 'package:vet_app_mobile/shared/types/result.dart';

/// A backend whose answer to `GET /account/deletion` arrives when the test says.
class _SlowDeletionBackend implements AccountDeletionRemoteDataSource {
  final answer = Completer<Result<DeletionStatus>>();

  @override
  Future<Result<DeletionStatus>> fetch() => answer.future;

  @override
  Future<Result<DeletionStatus>> cancel() => throw UnimplementedError();

  @override
  Future<Result<void>> deleteNow() => throw UnimplementedError();
}

Widget _app(AccountDeletionRemoteDataSource source) {
  AppLocaleHolder.current = const Locale('it');
  return MaterialApp(
    locale: const Locale('it'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: DeleteAccountPage(deletionSource: source),
  );
}

String _day(int days) =>
    formatAppDate(DateTime.now().add(Duration(days: days)), appNumericDatePattern());

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(AgeStore.restoreDefault);

  testWidgets('the period note shows before the server answers and the form does not move', (
    tester,
  ) async {
    final backend = _SlowDeletionBackend();
    await tester.pumpWidget(_app(backend));
    await tester.pump();

    // Before the answer: the default period (30 days) and today + 30.
    expect(find.textContaining('Per 30 giorni'), findsOneWidget);
    expect(find.textContaining('Dopo il ${_day(30)}'), findsOneWidget);
    final before = tester.getTopLeft(find.byType(TextFormField));

    backend.answer.complete(Result.success(const DeletionStatus(pending: false, graceDays: 30)));
    await tester.pumpAndSettle();

    expect(find.textContaining('Per 30 giorni'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(TextFormField)), before);
  });

  testWidgets("the server's period replaces the default", (tester) async {
    final backend = _SlowDeletionBackend();
    await tester.pumpWidget(_app(backend));
    await tester.pump();
    expect(find.textContaining('Per 30 giorni'), findsOneWidget);

    backend.answer.complete(Result.success(const DeletionStatus(pending: false, graceDays: 14)));
    await tester.pumpAndSettle();

    expect(find.textContaining('Per 30 giorni'), findsNothing);
    expect(find.textContaining('Per 14 giorni'), findsOneWidget);
    expect(find.textContaining('Dopo il ${_day(14)}'), findsOneWidget);
  });

  testWidgets('if the server cannot be reached the default note stays', (tester) async {
    final backend = _SlowDeletionBackend();
    await tester.pumpWidget(_app(backend));
    await tester.pump();

    backend.answer.complete(Result.failure(const AppNetworkError(code: 'account_deletion_timeout')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Per 30 giorni'), findsOneWidget);
    expect(find.textContaining('Dopo il ${_day(30)}'), findsOneWidget);
  });
}
