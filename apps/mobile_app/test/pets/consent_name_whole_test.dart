import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/medical_record_consent_card.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../support/large_text.dart';

/// Round 54, col-est-accessibile 4: «Cartella clinica di Non…». Whose records they are is
/// part of what is agreed to: the name is never cut.
void main() {
  setUpAll(() async {
    await loadRealFonts();
    await initializeAllDates();
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PetDemoStore.instance.reset();
  });

  testWidgets('the consent to the clinical records says the whole name of the animal',
      (tester) async {
    await onEveryPhone(tester, (width, where, locale) async {
      await tester.pumpWidget(phoneApp(
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: MedicalRecordConsentCard(pet: nonnoGigi),
          ),
        ),
        locale: locale,
      ));
      await settle(tester);
      final title =
          find.text(lookupAppLocalizations(locale).petsConsentCardTitle('Nonno Gigi'));
      expect(title, findsOneWidget, reason: where);
      expect(wordsNotWhole(tester, title), isEmpty, reason: where);
    });
  });
}
