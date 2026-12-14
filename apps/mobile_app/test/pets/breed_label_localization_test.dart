import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_breed_names_i18n.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_breeds.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_species_breeds.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_value_labels.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// The fixed breed entries are STORED in Italian but read in the app's language
/// (test network: «Meticcio / incrocio» showed in Italian in the Spanish app).
void main() {
  tearDown(() => AppLocaleHolder.current = const Locale('it'));

  test(
      'the pinned and generic entries follow the language, free text passes through',
      () {
    AppLocaleHolder.current = const Locale('es');
    expect(localizedBreedLabel(meticcioBreedLabel), 'Mestizo / cruce');
    expect(
        localizedBreedLabel(catMeticcioBreedLabel), 'Mestizo / europeo común');
    expect(localizedBreedLabel(otherBreedLabel), 'Otra raza (escríbela)');
    expect(localizedBreedLabel(otherEntryLabel), 'Otra especie (escríbela)');
    expect(localizedBreedLabel('Labrador Retriever'), 'Labrador Retriever');

    AppLocaleHolder.current = const Locale('it');
    expect(localizedBreedLabel(meticcioBreedLabel), meticcioBreedLabel);
  });

  test(
      'every pinned label of every category has a translation in every language',
      () {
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

  List<String> allListed() => [
        ...fciDogBreeds,
        ...fifeCatBreeds,
        ...smallMammalBreeds,
        ...birdBreeds,
        ...reptileAmphibianBreeds,
        ...otherAnimalBreeds,
        ...fishBreeds,
      ];

  test('known breeds are shown in the language of the app', () {
    const expected = {
      'it': ['Pastore tedesco', 'Coniglio ariete', 'Barboncino', 'Persiano'],
      'en': ['German Shepherd Dog', 'Lop rabbit', 'Poodle', 'Persian'],
      'es': ['Pastor alemán', 'Conejo belier', 'Caniche', 'Persa'],
      'de': ['Deutscher Schäferhund', 'Widderkaninchen', 'Pudel', 'Perser'],
      'fr': ['Berger allemand', 'Lapin bélier', 'Caniche', 'Persan'],
    };
    const stored = [
      'Pastore tedesco',
      'Coniglio ariete',
      'Barboncino',
      'Persiano'
    ];
    for (final entry in expected.entries) {
      AppLocaleHolder.current = Locale(entry.key);
      for (var i = 0; i < stored.length; i++) {
        expect(localizedBreedLabel(stored[i]), entry.value[i],
            reason: entry.key);
      }
    }
  });

  test('a scientific name in brackets is kept after the translated name', () {
    AppLocaleHolder.current = const Locale('es');
    expect(localizedBreedLabel('Drago barbuto (Pogona vitticeps)'),
        'Dragón barbudo (Pogona vitticeps)');
    expect(localizedBreedLabel('Calopsite'), 'Ninfa');
  });

  test('a free-text or unknown breed shows as typed, in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      AppLocaleHolder.current = locale;
      expect(
          localizedBreedLabel('Il mio cane speciale'), 'Il mio cane speciale');
      expect(localizedBreedLabel('Border Collie'), 'Border Collie');
    }
  });

  test('every translated name belongs to a listed breed and has 4 parts', () {
    final listed = allListed().toSet();
    final bases = listed.map(breedCommonName).toSet();
    for (final key in translatedBreedKeys) {
      expect(listed.contains(key) || bases.contains(key), isTrue, reason: key);
    }
    for (final breed in listed) {
      for (final lang in ['en', 'es', 'de', 'fr']) {
        final name = translatedBreedName(breed, lang);
        if (name != null) expect(name.trim(), isNotEmpty);
      }
    }
  });

  test('search finds a breed by the displayed name and by the Italian one', () {
    AppLocaleHolder.current = const Locale('es');
    expect(breedMatchesQuery('Pastore tedesco', 'pastor aleman'), isTrue);
    expect(breedMatchesQuery('Pastore tedesco', 'pastore ted'), isTrue);
    expect(breedMatchesQuery('Pastore tedesco', 'caniche'), isFalse);
    AppLocaleHolder.current = const Locale('de');
    expect(breedMatchesQuery('Pastore tedesco', 'schaferhund'), isTrue);
    expect(breedMatchesQuery('Pastore tedesco', 'deutscher'), isTrue);
  });

  test(
      'the picker order follows the displayed name and keeps the stored values',
      () {
    final options = [
      meticcioBreedLabel,
      'Pastore tedesco',
      'Barboncino',
      'Alano',
      'Boxer',
      otherBreedLabel,
    ];
    AppLocaleHolder.current = const Locale('es');
    // es: Bóxer, Caniche, Gran danés, Pastor alemán
    expect(sortedBreedsForDisplay(options), [
      meticcioBreedLabel,
      'Boxer',
      'Barboncino',
      'Alano',
      'Pastore tedesco',
      otherBreedLabel,
    ]);
    AppLocaleHolder.current = const Locale('it');
    expect(sortedBreedsForDisplay(options), [
      meticcioBreedLabel,
      'Alano',
      'Barboncino',
      'Boxer',
      'Pastore tedesco',
      otherBreedLabel,
    ]);
  });

  test('a breed saved in lower case is still translated', () {
    AppLocaleHolder.current = const Locale('es');
    expect(localizedBreedLabel('pastore tedesco'),
        localizedBreedLabel('Pastore tedesco'));
    expect(localizedBreedLabel('pastore tedesco'), isNot('pastore tedesco'));
    AppLocaleHolder.current = const Locale('it');
    expect(localizedBreedLabel('pastore tedesco'), 'pastore tedesco');
  });

  test('two Italian names of one breed show once in another language', () {
    const options = ['Alano', 'Dogo tedesco', 'Beagle'];
    AppLocaleHolder.current = const Locale('es');
    expect(sortedBreedsForDisplay(options).length, 2);
    AppLocaleHolder.current = const Locale('it');
    expect(sortedBreedsForDisplay(options).length, 3);
  });
}
