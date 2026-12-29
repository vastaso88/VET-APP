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

  for (final compact in [false, true]) {
    testWidgets('trial sheet offers both choices once per threshold day (compact: $compact)', (tester) async {
      tester.view.physicalSize = compact ? const Size(320, 568) : const Size(390, 824);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = compact ? 2.0 : 1.0;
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
        home: Scaffold(
          bottomNavigationBar: SizedBox(
            height: 64,
            child: TextButton(onPressed: () {}, child: const Text('other tab')),
          ),
          body: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => unawaited(showTrialCountdownIfDue(context, status)),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      // A root modal also covers the enclosing tab bar, not just its child route.
      expect(find.text('other tab').hitTestable(), findsNothing);
      expect(tester.getRect(find.byType(BottomSheet)).bottom,
          closeTo(tester.view.physicalSize.height, 1));
      expect(find.text(appL10n.billingTrialDialogTitle(8)), findsOneWidget);
      expect(find.text(appL10n.billingTrialDialogSeePlans), findsOneWidget);
      if (!compact) {
        final plan = find.text(appL10n.billingTrialDialogSeePlans);
        final arrow = find.byIcon(Icons.arrow_forward_rounded);
        expect(tester.getCenter(arrow).dx, greaterThan(tester.getCenter(plan).dx));
      }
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
      expect(find.text('other tab').hitTestable(), findsOneWidget);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
    });
  }
}
