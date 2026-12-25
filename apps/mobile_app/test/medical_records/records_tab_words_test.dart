import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pet_medical_records_tab.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';

import '../support/large_text.dart';

/// Round 54, col-est-accessibile 3: «Document/i», «Aggiung/i», «0 regis/trati». Tiles and
/// buttons go one under the other when a word would be cut in two.
void main() {
  setUpAll(() async {
    await loadRealFonts();
    await initializeAllDates();
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PetDemoStore.instance.reset();
  });

  testWidgets('Referti: no word cut in two in tiles and buttons', (tester) async {
    await onEveryPhone(tester, (width, where, locale) async {
      await tester
          .pumpWidget(phoneApp(PetDetailPage(pet: nonnoGigi, initialTab: 2), locale: locale));
      await settle(tester);
      final tab = find.byType(PetMedicalRecordsTab);
      expect(find.descendant(of: tab, matching: find.byType(FilledButton)), findsOneWidget);
      expect(wordsNotWhole(tester, tab), isEmpty, reason: where);
    });
  });

  testWidgets('Referti: on an ordinary phone the tiles stay two by two', (tester) async {
    setPhone(tester, const Size(390, 2000));
    await tester.pumpWidget(phoneApp(PetDetailPage(pet: nonnoGigi, initialTab: 2)));
    await settle(tester);
    expect(tester.getTopLeft(find.text('Visite')).dy, tester.getTopLeft(find.text('Esami')).dy);
    expect(tester.getTopLeft(find.text('Aggiungi')).dy, tester.getTopLeft(find.text('Invia')).dy);
  });
}
