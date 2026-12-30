import '../../../l10n/date_formats.dart';
import '../../../l10n/l10n.dart';
import '../../monitoring/domain/body_condition.dart';
import 'pet_breed_names_i18n.dart';
import 'pet_breeds.dart';
import 'pet_details.dart';
import 'pet_species_breeds.dart';
import 'pet_format.dart';

/// Display labels for pet values that are STORED (and sent to the backend)
/// as fixed Italian strings: the stored value never changes, only what the
/// owner reads. Unknown values (e.g. a free-typed species) pass through.
String localizedSpeciesLabel(String stored) {
  final l10n = appL10n;
  return switch (stored.trim().toLowerCase()) {
    'cane' => l10n.petsValueSpeciesDog,
    'gatto' => l10n.petsValueSpeciesCat,
    'piccoli mammiferi' => l10n.petsValueSpeciesSmallMammals,
    'uccello' => l10n.petsValueSpeciesBird,
    'rettili e anfibi' => l10n.petsValueSpeciesReptiles,
    'pesce' => l10n.petsValueSpeciesFish,
    'altro' => l10n.petsValueSpeciesOther,
    'tutti' => l10n.petsValueSpeciesAll,
    _ => stored,
  };
}

/// Display label for a breed/species entry that is STORED as a fixed Italian
/// string (the pinned "Meticcio / incrocio", the "Altro ..." generics and the
/// free-text entries). Real breed names and free text pass through unchanged.
String localizedBreedLabel(String stored) {
  final l10n = appL10n;
  return switch (stored) {
    meticcioBreedLabel => l10n.petsBreedMixedDog,
    catMeticcioBreedLabel => l10n.petsBreedMixedCat,
    otherBreedLabel => l10n.petsBreedOtherDogCat,
    otherEntryLabel => l10n.petsBreedOtherSpecies,
    rabbitGenericBreedLabel => l10n.petsBreedGenericRabbit,
    rodentGenericBreedLabel => l10n.petsBreedGenericRodent,
    smallMammalGenericBreedLabel => l10n.petsBreedGenericSmallMammal,
    birdGenericBreedLabel => l10n.petsBreedGenericBird,
    reptileGenericBreedLabel => l10n.petsBreedGenericReptile,
    amphibianGenericBreedLabel => l10n.petsBreedGenericAmphibian,
    fishGenericLabel => l10n.petsBreedGenericFish,
    animalGenericBreedLabel => l10n.petsBreedGenericAnimal,
    _ => translatedBreedName(stored, AppLocaleHolder.current.languageCode) ??
        stored,
  };
}

/// [breeds] ordered for the picker in the current language: the pinned entries
/// stay first, in their order; the others follow alphabetically by the name the
/// owner reads; the free-text entry stays last. The stored (Italian) values are
/// returned unchanged.
List<String> sortedBreedsForDisplay(List<String> breeds) {
  final pinned = breeds.where(isPinnedBreedEntry).toList();
  final freeText = breeds.where(isOtherBreedEntry).toList();
  final rest = [
    for (final breed in breeds)
      if (!isPinnedBreedEntry(breed) && !isOtherBreedEntry(breed)) breed,
  ];
  final keys = {
    for (final breed in rest) breed: foldBreedText(localizedBreedLabel(breed))
  };
  rest.sort((a, b) => keys[a]!.compareTo(keys[b]!));
  // Two Italian names of one breed (Alano / Dogo tedesco, Bracco tedesco /
  // Cane da ferma tedesco) read the same in another language: show it once.
  final seen = <String>{};
  final unique = [
    for (final breed in rest)
      if (seen.add(keys[breed]!)) breed,
  ];
  return [...pinned, ...unique, ...freeText];
}

/// "Razza" for dogs and cats, "Specie" for every other animal (a budgerigar is
/// a species of bird, not a breed of it).
String petBreedFieldLabel(AppLocalizations t, String? species) =>
    speciesUsesBreedWord(species)
        ? t.petsFormBreedLabel
        : t.petsFormBreedSpeciesLabel;

/// Display label for a stored sex value (see `PetDemoStore.sexOptions`).
String localizedSexLabel(String stored) {
  final l10n = appL10n;
  return switch (stored) {
    'Maschio' => l10n.petsValueSexMale,
    'Femmina' => l10n.petsValueSexFemale,
    'Sconosciuto' => l10n.petsFormSexUnknown,
    'Maschio intero' => l10n.petsValueSexMaleIntact,
    'Maschio castrato' => l10n.petsValueSexMaleNeutered,
    'Femmina intera' => l10n.petsValueSexFemaleIntact,
    'Femmina sterilizzata' => l10n.petsValueSexFemaleSpayed,
    _ => stored,
  };
}

/// Display label for a stored body condition code (see [BodyCondition]).
String localizedBodyConditionLabel(String stored) =>
    BodyCondition.fromCode(stored)?.label ?? stored;

/// Display label for a stored activity level code (see `petActivityLevels`).
String localizedActivityLevelLabel(String stored) {
  final l10n = appL10n;
  return switch (stored) {
    'sedentary' => l10n.petsValueActivitySedentary,
    'normal' => l10n.petsValueActivityNormal,
    'active' => l10n.petsValueActivityActive,
    _ => stored,
  };
}

/// Display label for a stored dog size class (see `PetDemoStore.dogSizeCategories`).
String localizedDogSizeLabel(String stored) {
  final l10n = appL10n;
  return switch (stored) {
    'Toy' => l10n.petsValueDogSizeToy,
    'Piccola' => l10n.petsValueDogSizeSmall,
    'Media' => l10n.petsValueDogSizeMedium,
    'Grande' => l10n.petsValueDogSizeLarge,
    'Gigante' => l10n.petsValueDogSizeGiant,
    _ => stored,
  };
}

/// Display text for a stored birth date label. The stored label is always
/// Italian ("05 mag 2021", "mag 2021", "2021"); this re-renders its month in
/// the app language and leaves anything unreadable untouched.
String localizedBirthDateLabel(String stored) {
  final date = parsePetBirthDateLabel(stored);
  if (date == null) return stored;
  final parts = stored.trim().split(RegExp(r'\s+'));
  final month = appShortMonths()[date.month - 1];
  return switch (parts.length) {
    3 => '${date.day.toString().padLeft(2, '0')} $month ${date.year}',
    2 => '$month ${date.year}',
    _ => stored,
  };
}
