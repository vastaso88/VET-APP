import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_pets_section.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_data_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_form_fields.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_picker.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_sections.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../support/large_text.dart';

/// Round 54, col-est-accessibile 9 and 11: «Masc/hio», «Caratteristich/e», names down to
/// «Non…», a label stuck to its value.
void main() {
  setUpAll(() async {
    await loadRealFonts();
    await initializeAllDates();
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PetDemoStore.instance.reset();
  });

  testWidgets('sex and breed choices, titles and labels of Dati animale: whole words',
      (tester) async {
    await onEveryPhone(tester, (width, where, locale) async {
      await tester.pumpWidget(phoneApp(
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(children: [
              PetSexField(value: 'Maschio', onChanged: (_) {}),
              PetTwoWayToggle(
                firstLabel: lookupAppLocalizations(locale).petsWizardPureBred,
                secondLabel: lookupAppLocalizations(locale).petsWizardMixedBreed,
                secondSelected: false,
                onChanged: (_) {},
              ),
            ]),
          ),
        ),
        locale: locale,
      ));
      await tester.pump();
      expect(wordsNotWhole(tester, find.byType(SegmentedButton<String>)), isEmpty, reason: where);
      expect(wordsNotWhole(tester, find.byType(SegmentedButton<bool>)), isEmpty, reason: where);

      await tester.pumpWidget(
          phoneApp(PetDataPage(petId: nonnoGigi.id, initialPet: nonnoGigi), locale: locale));
      await settle(tester);
      expect(wordsNotWhole(tester, find.byType(PetSection)), isEmpty, reason: where);
    });
  });

  testWidgets('sex choices stay side by side on an ordinary phone', (tester) async {
    for (final locale in AppLocalizations.supportedLocales) {
      AppLocaleHolder.current = locale;
      setPhone(tester, Size(locale.languageCode == 'it' ? 360 : 412, 800));
      await tester.pumpWidget(phoneApp(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(32),
            child: PetSexField(value: null, onChanged: (_) {}),
          ),
        ),
        locale: locale,
      ));
      expect(tester.widget<SegmentedButton<String>>(find.byType(SegmentedButton<String>)).direction,
          Axis.horizontal,
          reason: locale.languageCode);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a label and its value never touch', (tester) async {
    setPhone(tester, const Size(320, 568));
    await tester.pumpWidget(phoneApp(const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(32),
        child: PetInfoRow(label: 'Colore del mantello', value: 'Non indicato'),
      ),
    )));
    expect(
      tester.getTopLeft(find.text('Non indicato')).dx -
          tester.getTopRight(find.text('Colore del mantello')).dx,
      greaterThanOrEqualTo(8),
    );
  });

  testWidgets('the name of an animal is whole on its card in Home and in «Per quale animale?»',
      (tester) async {
    await onEveryPhone(tester, (width, where, locale) async {
      final other = nonnoGigi.copyWith(id: 'other', name: 'Giallo');
      await tester.pumpWidget(phoneApp(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: HomePetsSection(
              pets: [nonnoGigi, other],
              loading: false,
              failed: false,
              onlyMemories: false,
              onOpenPet: (_) {},
              onAdd: () {},
              onRetry: () {},
            ),
          ),
        ),
        locale: locale,
      ));
      await tester.pump();
      expect(wordsNotWhole(tester, find.text('Nonno Gigi')), isEmpty, reason: 'Home, $where');

      await tester.pumpWidget(phoneApp(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPetPicker(context, [nonnoGigi, other]),
              child: const Text('apri'),
            ),
          ),
        ),
        locale: locale,
      ));
      await tester.tap(find.text('apri'));
      await settle(tester);
      expect(wordsNotWhole(tester, find.byKey(const ValueKey('pick-pet-pet-cat'))), isEmpty,
          reason: 'picker, $where');
    });
  });
}
