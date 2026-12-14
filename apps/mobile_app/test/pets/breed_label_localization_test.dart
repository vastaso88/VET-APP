import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_breeds.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_species_breeds.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_value_labels.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// The fixed breed entries are STORED in Italian but read in the app's language
/// (test network: «Meticcio / incrocio» showed in Italian in the Spanish app).
void main() {
  tearDown(() => AppLocaleHolder.current = const Locale('it'));

  test('the pinned and generic entries follow the language, free text passes through', () {
    AppLocaleHolder.current = const Locale('es');
    expect(localizedBreedLabel(meticcioBreedLabel), 'Mestizo / cruce');
    expect(localizedBreedLabel(catMeticcioBreedLabel), 'Mestizo / europeo común');
    expect(localizedBreedLabel(otherBreedLabel), 'Otra raza (escríbela)');
    expect(localizedBreedLabel(otherEntryLabel), 'Otra especie (escríbela)');
    expect(localizedBreedLabel('Labrador Retriever'), 'Labrador Retriever');

    AppLocaleHolder.current = const Locale('it');
    expect(localizedBreedLabel(meticcioBreedLabel), meticcioBreedLabel);
  });

  test('every pinned label of every category has a translation in every language', () {
    final pinned = [
      meticcioBreedLabel,
      catMeticcioBreedLabel,
      otherBreedLabel,
      otherEntryLabel,
      ...speciesPinnedLabels,
    ];
    for (final locale in AppLocalizations.supportedLocales) {
      AppLocaleHolder.current = locale;
      if (locale.languageCode == 'it') continue;
      for (final label in pinned) {
        expect(localizedBreedLabel(label), isNot(label),
            reason: '$label in ${locale.languageCode}');
      }
    }
  });
}
