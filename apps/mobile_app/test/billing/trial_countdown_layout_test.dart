import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/auth/data/auth_repository_factory.dart';
import 'package:vet_app_mobile/features/billing/domain/subscription_status.dart';
import 'package:vet_app_mobile/features/billing/presentation/trial_countdown_dialog.dart';
import 'package:vet_app_mobile/shared/auth/auth_credentials.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

void main() {
  final auth = const AuthRepositoryFactory().create();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    expect(const AppRuntimeConfigLoader().load().hasSupabaseCredentials, isFalse);
    await auth.signInWithPassword(const AuthEmailPasswordCredentials(
      email: 'demo@vetapp.local', password: 'VETAPP'), rememberMe: false);
    expect(auth.currentContext.user?.id, 'user_demo');
  });
  tearDown(() async { await auth.signOut(); });

  testWidgets('trial sheet offers both choices and only appears once on a threshold day', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final status = SubscriptionStatus(
      trialEndsAt: DateTime.now().add(const Duration(days: 7, hours: 12)),
      plan: null, isDeveloper: false, hasAccess: true,
    );
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => unawaited(showTrialCountdownIfDue(context, status)),
          child: const Text('open'),
        ),
      )),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text(appL10n.billingTrialDialogTitle(8)), findsOneWidget);
    expect(find.text(appL10n.billingTrialDialogSeePlans), findsOneWidget);
    final later = find.text(appL10n.billingTrialDialogLater);
    // ListView builds the off-screen secondary action lazily at 2x text.
    final scrollable = find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable));
    await tester.scrollUntilVisible(later.hitTestable(), 100, scrollable: scrollable);
    expect(later, findsOneWidget);
    await tester.pumpAndSettle();
    expect(later.hitTestable(), findsOneWidget);
    await tester.tap(later.hitTestable());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });
}
