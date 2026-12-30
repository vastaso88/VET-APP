import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/billing/data/billing_demo_store.dart';
import 'package:vet_app_mobile/features/billing/data/subscription_remote_data_source.dart';
import 'package:vet_app_mobile/features/billing/domain/billing_models.dart';
import 'package:vet_app_mobile/features/billing/domain/subscription_status.dart';
import 'package:vet_app_mobile/features/billing/domain/usage_meter.dart';
import 'package:vet_app_mobile/features/billing/presentation/widgets/plan_feature_list.dart';
import 'package:vet_app_mobile/features/billing/presentation/widgets/store_plan_offers.dart';
import 'package:vet_app_mobile/features/billing/presentation/widgets/usage_meter_card.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/errors/app_network_error.dart';
import 'package:vet_app_mobile/shared/types/result.dart';

Map<String, dynamic> _entry(int used, int limit, String resetsOn) =>
    {'used': used, 'limit': limit, 'resets_on': resetsOn};

Map<String, dynamic> _usageJson({int week = 10, int month = 20, int deep = 1}) => {
      'questions_week': _entry(week, 125, '2026-12-18'),
      'questions_month': _entry(month, 310, '2027-01-01'),
      'deep_answers_month': _entry(deep, 45, '2027-01-01'),
    };

class _FakeSource implements SubscriptionRemoteDataSource {
  _FakeSource(this.usage);

  final UsageMeter? usage;

  @override
  Future<Result<SubscriptionStatus>> fetchStatus() async => Result.success(SubscriptionStatus(
        trialEndsAt: DateTime.now().add(const Duration(days: 9)),
        plan: PlanTier.pro,
        isDeveloper: false,
        hasAccess: true,
        usage: usage,
      ));

  @override
  Future<Result<SubscriptionStatus>> selectPlan(PlanTier plan) async =>
      Result.failure(const AppNetworkError(code: 'no', message: 'no'));
}

Widget _app(Widget child, {String language = 'it'}) {
  AppLocaleHolder.current = Locale(language);
  return MaterialApp(
    theme: AppTheme.light(),
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  tearDown(() => AppLocaleHolder.current = const Locale('it'));

  test('the usage is read from the status, and an unreadable one is left out', () {
    final meter = UsageMeter.fromJson(_usageJson(week: 100))!;
    expect(meter.questionsWeek.used, 100);
    expect(meter.questionsWeek.limit, 125);
    expect(meter.questionsMonth.resetsOn, DateTime(2027, 1, 1));
    expect(meter.questionsWeek.isNearLimit, isTrue); // 100 of 125 = 80%
    expect(meter.questionsMonth.isNearLimit, isFalse);
    expect(UsageMeter.fromJson(null), isNull);
    expect(UsageMeter.fromJson({'questions_week': _entry(1, 2, 'x')}), isNull);
  });

  test('the bar never goes past full and an allowance of zero is full', () {
    expect(UsageEntry(used: 500, limit: 125, resetsOn: _day).fraction, 1);
    expect(UsageEntry(used: 0, limit: 0, resetsOn: _day).fraction, 1);
    expect(UsageEntry(used: 79, limit: 100, resetsOn: _day).isNearLimit, isFalse);
    expect(UsageEntry(used: 80, limit: 100, resetsOn: _day).isNearLimit, isTrue);
  });

  testWidgets('the card shows the two question bars and the deep answers, in Italian',
      (tester) async {
    await tester.pumpWidget(_app(UsageMeterCard(meter: UsageMeter.fromJson(_usageJson())!)));

    expect(find.text('Il tuo consumo'), findsOneWidget);
    expect(find.text('Domande questa settimana'), findsOneWidget);
    expect(find.text('10 di 125'), findsOneWidget);
    expect(find.text('Si azzera venerdì alle 6:00'), findsOneWidget);
    expect(find.text('Domande questo mese'), findsOneWidget);
    expect(find.text('Risposte approfondite questo mese'), findsOneWidget);
    expect(find.text('Si azzera il 1° gennaio alle 6:00'), findsNWidgets(2));
    expect(find.byType(LinearProgressIndicator), findsNWidgets(3));
  });

  testWidgets('the card reads in the other languages too', (tester) async {
    await tester.pumpWidget(
        _app(UsageMeterCard(meter: UsageMeter.fromJson(_usageJson())!), language: 'en'));
    expect(find.text('Your usage'), findsOneWidget);
    expect(find.text('Resets on Friday at 6:00 am'), findsOneWidget);
    expect(find.text('Resets on 1 January at 6:00 am'), findsNWidgets(2));
  });

  testWidgets('the chat note appears only past 80% and names the allowance closest to its end',
      (tester) async {
    await BillingDemoStore.instance.syncFromBackend(
        dataSource: _FakeSource(UsageMeter.fromJson(_usageJson(week: 60))!));
    await tester.pumpWidget(_app(const UsageNudge()));
    expect(find.byKey(const ValueKey('chat-usage-nudge')), findsNothing);

    await BillingDemoStore.instance.syncFromBackend(
        dataSource: _FakeSource(UsageMeter.fromJson(_usageJson(week: 110, month: 300))!));
    await tester.pump();
    final note = tester.widget<Text>(find.byKey(const ValueKey('chat-usage-nudge')));
    // 300 of 310 (97%) is closer to its end than 110 of 125 (88%).
    expect(note.data, 'Domande questo mese: 300 di 310. Si azzera il 1° gennaio alle 6:00.');

    await BillingDemoStore.instance.syncFromBackend(dataSource: _FakeSource(null));
    await tester.pump();
    expect(find.byKey(const ValueKey('chat-usage-nudge')), findsNothing);
  });
  testWidgets('the plan line says that the answers to clarifying questions count too',
      (tester) async {
    await tester.pumpWidget(_app(const PlanFeatureList(features: [
      PlanFeature(PlanFeatureId.limitQuestions, perWeek: 125, perMonth: 310),
    ])));
    expect(find.text('125 domande a settimana · 310 al mese'), findsOneWidget);
    expect(find.text('Contano anche le risposte alle domande di chiarimento della chat.'),
        findsOneWidget);
  });

  testWidgets('under the purchase button the notices go to the account e-mail', (tester) async {
    Widget offers(String? email) => _app(StorePlanOffers(
          cycle: BillingCycle.monthly,
          onCycleChanged: (_) {},
          priceFor: (_) => '8,59 €',
          featuresFor: (_) => const [],
          current: null,
          storeName: 'Google',
          busy: false,
          onBuy: (_) {},
          email: email,
        ));
    await tester.pumpWidget(offers('anna@example.com'));
    expect(find.text('Gli avvisi di rinnovo arrivano a anna@example.com.'), findsNWidgets(3));
    await tester.pumpWidget(offers(null));
    expect(find.byKey(const ValueKey('renewal-notices-line')), findsNothing);
  });
}

final _day = DateTime(2026, 12, 18);
