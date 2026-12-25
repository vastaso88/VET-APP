import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_create_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pet_create_refused_message.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';
import 'package:vet_app_mobile/shared/widgets/pet_loader.dart';

/// The pet limit is checked BEFORE the four-step form opens (test network, Android).
({int? limit, String? upgradePlan}) _plus() => (limit: 2, upgradePlan: 'Pro');

Future<void> _pump(
  WidgetTester tester, {
  required int activePets,
  required ({int? limit, String? upgradePlan}) Function() plan,
  required List<bool> opened,
  Future<void> Function()? readPlan,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => opened.add(
            await openPetCreateChecked(context,
                planLimit: plan, activePets: activePets, readPlan: readPlan),
          ),
          child: const Text('add'),
        ),
      ),
    ),
  );
}

void main() {
  test('only the active pets are counted against the limit', () {
    expect(petLimitReached(planLimit: _plus, activePets: 1), isFalse);
    expect(petLimitReached(planLimit: _plus, activePets: 2), isTrue);
    expect(petLimitReached(planLimit: _plus, activePets: 3), isTrue);
    // No limit known (or none): the server decides.
    expect(petLimitReached(planLimit: () => (limit: null, upgradePlan: null), activePets: 9),
        isFalse);
  });

  testWidgets('at the limit the owner gets the refusal with the number and the next plan',
      (tester) async {
    final opened = <bool>[];
    await _pump(tester, activePets: 2, plan: _plus, opened: opened);

    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('pet-create-refused')), findsOneWidget);
    expect(find.textContaining('consente 2 animali'), findsOneWidget);
    expect(find.textContaining('piano Pro'), findsOneWidget);
    expect(find.byType(PetCreatePage), findsNothing);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(opened, [false]);
  });

  // Collaudo giro 54: 2-3 seconds of silence after «Aggiungi».
  testWidgets('while the plan is read again the wait is shown', (tester) async {
    final opened = <bool>[];
    final plan = Completer<void>();
    await _pump(tester,
        activePets: 2, plan: _plus, opened: opened, readPlan: () => plan.future);

    await tester.tap(find.text('add'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(PetLoader), findsOneWidget);
    expect(find.byKey(const ValueKey('pet-create-refused')), findsNothing);

    plan.complete();
    await tester.pumpAndSettle();
    expect(find.byType(PetLoader), findsNothing);
    expect(find.byKey(const ValueKey('pet-create-refused')), findsOneWidget);
  });

  testWidgets('below the limit the form opens', (tester) async {
    final opened = <bool>[];
    await _pump(tester, activePets: 1, plan: _plus, opened: opened);

    await tester.tap(find.text('add'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const ValueKey('pet-create-refused')), findsNothing);
    expect(find.byType(PetCreatePage), findsOneWidget);
  });
}
