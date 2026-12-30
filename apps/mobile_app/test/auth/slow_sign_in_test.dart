import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthApiException, AuthRetryableFetchException;
import 'package:vet_app_mobile/features/auth/data/supabase_auth_remote_data_source.dart';
import 'package:vet_app_mobile/features/auth/domain/auth_repository.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/auth/auth.dart';
import 'package:vet_app_mobile/shared/errors/app_auth_error.dart';
import 'package:vet_app_mobile/shared/types/result.dart';

class _SlowRepository implements AuthRepository {
  final answer = Completer<Result<AuthContext>>();

  @override
  Future<Result<AuthContext>> signInWithPassword(
    AuthEmailPasswordCredentials credentials, {
    bool rememberMe = true,
  }) =>
      answer.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('a busy server is asked once more', () {
    test('the second answer counts', () async {
      var calls = 0;
      final value = await againWhenServerIsBusy(() async {
        calls++;
        if (calls == 1) {
          throw AuthRetryableFetchException(message: 'upstream request timeout', statusCode: '504');
        }
        return 'in';
      }, pause: Duration.zero);
      expect((value, calls), ('in', 2));
    });

    test('never a third time', () async {
      var calls = 0;
      await expectLater(
        againWhenServerIsBusy<String>(() async {
          calls++;
          throw AuthRetryableFetchException(message: 'busy', statusCode: '503');
        }, pause: Duration.zero),
        throwsA(isA<AuthRetryableFetchException>()),
      );
      expect(calls, 2);
    });

    test('a wrong password or a missing network goes straight to the person', () async {
      for (final error in [
        AuthApiException('Invalid login credentials', statusCode: '400'),
        AuthRetryableFetchException(message: 'ClientException: Failed host lookup'),
      ]) {
        var calls = 0;
        await expectLater(
          againWhenServerIsBusy<String>(() async {
            calls++;
            throw error;
          }, pause: Duration.zero),
          throwsA(same(error)),
        );
        expect(calls, 1);
      }
    });
  });

  testWidgets('a slow sign-in says so, and a failed one gives the form back', (tester) async {
    AppLocaleHolder.current = const Locale('it');
    final repository = _SlowRepository();
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: LoginPage(repository: repository),
    ));
    await tester.enterText(find.byType(TextFormField).at(0), 'mario@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'Prova1234!');
    final button = find.ancestor(
      of: find.text(appL10n.authLoginButton),
      matching: find.bySubtype<ButtonStyleButton>(),
    );
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    expect(find.text(appL10n.authLoginLoadingMessage), findsOneWidget);

    await tester.pump(loginSlowAfter + const Duration(milliseconds: 100));
    expect(find.text(appL10n.authLoginSlowMessage), findsOneWidget);

    repository.answer.complete(Result.failure(
      const AppAuthError(code: '504', message: 'upstream request timeout'),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('upstream'), findsNothing);
    expect(find.text(appL10n.authErrorServerBusy), findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(button).onPressed, isNotNull);
  });
}
