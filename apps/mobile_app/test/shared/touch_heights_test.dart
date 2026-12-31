import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_data_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_form_fields.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/reminder_page_parts.dart';
import 'package:vet_app_mobile/shared/widgets/pill_row.dart';

import '../support/large_text.dart';

/// Round 54, col-est-accessibile 8: what is touched is at least 48 high, for the finger
/// and for the screen reader's rectangle, however small it is drawn.
void main() {
  setUpAll(loadRealFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PetDemoStore.instance.reset();
  });

  testWidgets('the animal in the bar of its page opens its data', (tester) async {
    final handle = tester.ensureSemantics();
    setPhone(tester, const Size(320, 568));
    await tester.pumpWidget(phoneApp(PetDetailPage(pet: samplePets.first)));
    await tester.pump(const Duration(milliseconds: 100));
    // A dog without a microchip: the label says that too.
    final animal = find.bySemanticsLabel(RegExp('^Dati animale'));
    final area = tester.getRect(animal);
    expect(area.shortestSide, greaterThanOrEqualTo(48));
    expect(tester.getSemantics(animal).rect.shortestSide, greaterThanOrEqualTo(48));
    await tester.tapAt(Offset(area.center.dx, area.bottom - 1));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(PetDataPage), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the species of a new animal, also at the edge of its area', (tester) async {
    final handle = tester.ensureSemantics();
    setPhone(tester, const Size(320, 568));
    String? chosen;
    await tester.pumpWidget(phoneApp(Scaffold(
      body: PetSpeciesChips(
        value: null,
        onChanged: (species) => chosen = species,
        validator: (_) => null,
      ),
    )));
    final chip = find.bySemanticsLabel('Gatto');
    final area = tester.getRect(chip);
    expect(area.height, greaterThanOrEqualTo(48));
    expect(tester.getSemantics(chip).rect.height, greaterThanOrEqualTo(48));
    await tester.tapAt(Offset(area.center.dx, area.bottom - 1));
    expect(chosen, 'Gatto');
    handle.dispose();
  });

  testWidgets('a filter pill answers over and under its drawn edge', (tester) async {
    setPhone(tester, const Size(320, 568));
    var taps = 0;
    await tester.pumpWidget(phoneApp(Scaffold(
      body: PillRow(children: [
        ReminderChoicePill(label: 'Tutti', selected: false, onTap: () => taps++),
      ]),
    )));
    final row = tester.getRect(find.byType(PillRow));
    expect(row.height, greaterThanOrEqualTo(48));
    final x = tester.getCenter(find.text('Tutti')).dx;
    await tester.tapAt(Offset(x, row.top + 1));
    await tester.tapAt(Offset(x, row.bottom - 1));
    expect(taps, 2);
  });

  testWidgets('the choices of a reminder, also for the screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    setPhone(tester, const Size(390, 844));
    await tester.pumpWidget(phoneApp(Scaffold(
      body: Center(
        child: ReminderKindChip(label: 'Tutto il giorno', selected: true, onTap: () {}),
      ),
    )));
    final chip = find.bySemanticsLabel('Tutto il giorno');
    expect(tester.getSemantics(chip).rect.height, greaterThanOrEqualTo(48));
    handle.dispose();
  });
}
