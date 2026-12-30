import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/billing/domain/billing_models.dart';
import 'package:vet_app_mobile/features/billing/domain/renewal_terms.dart';
import 'package:vet_app_mobile/features/billing/presentation/widgets/store_plan_offers.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

StorePrice _eur(double amount) => (amount: amount, currency: 'EUR');

/// «Risparmi il 16% sul mensile»: worked out from the prices of the store, never
/// more than it is, never written when it cannot be said.
void main() {
  test('rounded down, whatever the plan', () {
    expect(yearlySavingPercent(_eur(3.49), _eur(34.95)), 16); // 16.54
    expect(yearlySavingPercent(_eur(6.99), _eur(69.95)), 16); // 16.60
    expect(yearlySavingPercent(_eur(11.99), _eur(119.95)), 16); // 16.63
    expect(yearlySavingPercent(_eur(1), _eur(6)), 50);
    expect(yearlySavingPercent(_eur(10), _eur(119)), isNull, reason: 'less than one point');
  });

  test('nothing without two prices in the same currency and a real saving', () {
    expect(yearlySavingPercent(null, _eur(34.95)), isNull);
    expect(yearlySavingPercent(_eur(3.49), null), isNull);
    expect(yearlySavingPercent(_eur(3.49), (amount: 34.95, currency: 'USD')), isNull);
    expect(yearlySavingPercent(_eur(1), _eur(12)), isNull);
    expect(yearlySavingPercent(_eur(1), _eur(13)), isNull);
    expect(yearlySavingPercent(_eur(0), _eur(10)), isNull);
    expect(yearlySavingPercent(_eur(3), _eur(0)), isNull);
  });

  Future<void> pump(WidgetTester tester, BillingCycle cycle, int? Function(PlanTier) saving) =>
      tester.pumpWidget(MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: StorePlanOffers(
              cycle: cycle,
              onCycleChanged: (_) {},
              priceFor: (_) => '34,95 €',
              yearlySavingFor: saving,
              featuresFor: (_) => const [],
              current: null,
              storeName: 'Google',
              busy: false,
              onBuy: (_) {},
            ),
          ),
        ),
      ));

  testWidgets('written with the year only, and only when there is one', (tester) async {
    await pump(tester, BillingCycle.yearly, (tier) => tier == PlanTier.pro ? 16 : null);
    expect(find.text('Risparmi il 16% sul mensile'), findsOneWidget);
    await pump(tester, BillingCycle.monthly, (_) => 16);
    expect(find.textContaining('Risparmi'), findsNothing);
  });
}
