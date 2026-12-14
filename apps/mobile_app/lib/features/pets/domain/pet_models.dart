import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../settings/domain/unit_conversion.dart';
import '../../settings/domain/unit_system.dart';
import 'pet_details.dart';
import 'pet_value_labels.dart';
import '../../../design_system/tokens/app_colors.dart';

/// One species' headcount within an aquarium population — split by sex
/// (fish are usually stocked and sexed that way, unlike a single pet with
/// one "Sesso" field) e.g. "Guppy" — 3 males, 5 females.
class FishStock {
  const FishStock({required this.species, this.maleCount = 0, this.femaleCount = 0});

  final String species;
  final int maleCount;
  final int femaleCount;

  int get count => maleCount + femaleCount;

  FishStock copyWith({String? species, int? maleCount, int? femaleCount}) => FishStock(
        species: species ?? this.species,
        maleCount: maleCount ?? this.maleCount,
        femaleCount: femaleCount ?? this.femaleCount,
      );
}

/// Dimensions and setup details for an enclosure — an aquarium (fish), a
/// terrarium (reptiles/amphibians) or an aviary (birds). All fields are
/// optional free text/numbers: owners fill in whatever they actually know,
/// and [isEmpty] lets callers skip rendering the section entirely when
/// nothing was filled in.
class HabitatDetails {
  const HabitatDetails({
    this.lengthCm,
    this.widthCm,
    this.heightCm,
    this.volumeLiters,
    this.temperatureLabel = '',
    this.substrate = '',
    this.notes = '',
  });

  /// Enclosure dimensions in cm — three separate numbers (rather than one
  /// free-text "60×30×36 cm" field) so the × doesn't have to be typed, and
  /// so a tank's liters can be computed from them.
  final int? lengthCm;
  final int? widthCm;
  final int? heightCm;

  /// Tank volume — meaningful for an aquarium only. Defaults to
  /// length×width×height / 1000 but stays independently editable, since an
  /// owner may know the real volume better than the box dimensions imply
  /// (filter/decor displacement, a non-rectangular tank, etc).
  final int? volumeLiters;

  /// e.g. "24-26°C" — water temperature, or ambient/UVB-basking temperature.
  final String temperatureLabel;

  /// e.g. "Ghiaia fine", "Fibra di cocco".
  final String substrate;

  /// Catch-all for equipment that varies a lot by setup: filter, lighting,
  /// UVB lamp, humidity, plants, perches, decor.
  final String notes;

  bool get hasDimensions => lengthCm != null || widthCm != null || heightCm != null;

  /// e.g. "80×35×40 cm" — "?" fills in any dimension the owner left blank.
  String get dimensionsLabel {
    if (!hasDimensions) return '';
    String part(int? value) => value?.toString() ?? '?';
    return '${part(lengthCm)}×${part(widthCm)}×${part(heightCm)} cm';
  }

  /// [dimensionsLabel] in the owner's unit system (inches instead of cm).
  String dimensionsLabelIn(UnitSystem system) {
    if (!hasDimensions) return '';
    String part(int? value) =>
        value == null ? '?' : formatLengthIn(value, system).split(' ').first;
    return '${part(lengthCm)}×${part(widthCm)}×${part(heightCm)} ${lengthUnitName(system)}';
  }

  bool get isEmpty =>
      !hasDimensions &&
      volumeLiters == null &&
      temperatureLabel.trim().isEmpty &&
      substrate.trim().isEmpty &&
      notes.trim().isEmpty;
}

class PetProfile {
  const PetProfile({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.birthDateLabel,
    required this.sex,
    required this.weightLabel,
    required this.medicalNote,
    required this.healthBadge,
    required this.nextVisitLabel,
    required this.avatarEmoji,
    required this.accentColor,
    required this.identityColor,
    this.photoBytes,
    this.photoPath,
    this.medicalRecordConsentGranted,
    this.aquariumStock = const [],
    this.isMemorial = false,
    this.memorialDate,
    this.memorialBirthdayReminder = false,
    this.memorialWalksReminder = false,
    this.memorialPhotosReminder = false,
    this.habitat,
    this.dogSizeCategory,
    this.isSterilized,
    this.microchipNumber,
    this.coatColor,
    this.bodyCondition,
    this.activityLevel,
  });

  final String id;
  final String name;
  final String species;
  final String breed;
  final String birthDateLabel;
  final String sex;
  final String weightLabel;
  final String medicalNote;
  final String healthBadge;
  final String nextVisitLabel;
  final String avatarEmoji;
  final Color accentColor;

  /// When non-empty, this profile represents a whole aquarium rather than
  /// a single fish — [breed] is unused in that case, [breedLabel] instead
  /// summarizes the population.
  final List<FishStock> aquariumStock;

  bool get isAquarium => aquariumStock.isNotEmpty;

  /// The pet's identity color: picked by the owner, shown on the avatar
  /// badge, the Home calendar markers and its legend — always the same
  /// color for the same pet, unlike [accentColor] which is a pale,
  /// species-shared tone used for card backgrounds.
  final Color identityColor;

  /// Owner-picked photo, session-lifetime only (no backend storage in this
  /// demo). Null falls back to the plain letter avatar.
  final Uint8List? photoBytes;

  /// Storage path of the persisted profile photo (`pet-photos` bucket), used
  /// to load the image on a fresh session when [photoBytes] isn't in memory.
  final String? photoPath;

  /// Owner's per-pet decision on the chat reading this pet's clinical
  /// records (spec v3 §18). Null = never decided, which the chat treats as no.
  final bool? medicalRecordConsentGranted;

  /// True once the owner has moved this pet to Ricordi (memories) — it
  /// drops out of the active Animali list but its profile is kept.
  final bool isMemorial;

  /// The date of the loss, picked by the owner when moving the pet to
  /// Ricordi (docs/product/17_ricordi_animali.md).
  final DateTime? memorialDate;

  /// Memory reminders the owner chose for a pet in Ricordi — all off unless
  /// switched on (doc 17 §5): the birthday, the anniversaries of favourite
  /// walks, and photos taken on this day in past years.
  final bool memorialBirthdayReminder;
  final bool memorialWalksReminder;
  final bool memorialPhotosReminder;

  /// Aquarium/terrarium/aviary details — set only for species that live in
  /// an enclosure (Pesce, Rettili e anfibi, Uccello).
  final HabitatDetails? habitat;

  /// Size class (Toy/Piccola/Media/Grande/Gigante) — only meaningful when
  /// [species] is "Cane" and [breed] is "Altro", where there's no specific
  /// breed to infer a size range from.
  final String? dogSizeCategory;

  /// Neutering, separate from [sex] (profile v2, 2026-10-14). Null = not said.
  final bool? isSterilized;

  /// 15-digit ISO 11784 microchip number, digits only. Null/empty = none given.
  final String? microchipNumber;

  /// Free text, e.g. "nero e focato".
  final String? coatColor;

  /// One of [petBodyConditions] ("very_thin" ... "overweight"). Null = not said.
  final String? bodyCondition;

  /// One of [petActivityLevels]. Null = not said.
  final String? activityLevel;

  /// The kind of animal as the owner reads it: an aquarium is an "Acquario",
  /// not a "Pesce" (it holds many fish of several species).
  String get speciesDisplayLabel =>
      isAquarium ? appL10n.petsHabitatAquarium : localizedSpeciesLabel(species);

  String get title => '$name - $speciesDisplayLabel';

  String get breedLabel {
    if (isAquarium) {
      final totalFish = aquariumStock.fold<int>(0, (sum, stock) => sum + stock.count);
      final speciesCount = aquariumStock.length;
      final t = appL10n;
      return t.petsAquariumSummary(t.petsSpeciesCount(speciesCount), t.petsFishCount(totalFish));
    }
    if (breed.trim().isEmpty) {
      return speciesUsesBreedWord(species)
          ? appL10n.petsBreedUnspecified
          : appL10n.petsSpeciesUnspecified;
    }
    final size = dogSizeCategory;
    if (breed.trim() == 'Altro' && size != null && size.isNotEmpty) {
      return appL10n.petsBreedOtherWithSize(localizedDogSizeLabel(size));
    }
    return localizedBreedLabel(breed.trim());
  }

  PetProfile copyWith({
    String? id,
    String? name,
    String? species,
    String? breed,
    String? birthDateLabel,
    String? sex,
    String? weightLabel,
    String? medicalNote,
    String? healthBadge,
    String? nextVisitLabel,
    String? avatarEmoji,
    Color? accentColor,
    Color? identityColor,
    Uint8List? photoBytes,
    String? photoPath,
    bool? medicalRecordConsentGranted,
    bool clearPhoto = false,
    List<FishStock>? aquariumStock,
    bool? isMemorial,
    DateTime? memorialDate,
    bool clearMemorialDate = false,
    bool? memorialBirthdayReminder,
    bool? memorialWalksReminder,
    bool? memorialPhotosReminder,
    HabitatDetails? habitat,
    String? dogSizeCategory,
    bool clearDogSizeCategory = false,
    bool? isSterilized,
    String? microchipNumber,
    String? coatColor,
    String? bodyCondition,
    String? activityLevel,
    bool clearIsSterilized = false,
    bool clearMicrochipNumber = false,
    bool clearCoatColor = false,
    bool clearBodyCondition = false,
    bool clearActivityLevel = false,
  }) {
    return PetProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      birthDateLabel: birthDateLabel ?? this.birthDateLabel,
      sex: sex ?? this.sex,
      weightLabel: weightLabel ?? this.weightLabel,
      medicalNote: medicalNote ?? this.medicalNote,
      healthBadge: healthBadge ?? this.healthBadge,
      nextVisitLabel: nextVisitLabel ?? this.nextVisitLabel,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      accentColor: accentColor ?? this.accentColor,
      identityColor: identityColor ?? this.identityColor,
      // A photo given here is kept: [clearPhoto] only forgets the old one.
      photoBytes: photoBytes ?? (clearPhoto ? null : this.photoBytes),
      photoPath: photoPath ?? (clearPhoto ? null : this.photoPath),
      medicalRecordConsentGranted: medicalRecordConsentGranted ?? this.medicalRecordConsentGranted,
      aquariumStock: aquariumStock ?? this.aquariumStock,
      isMemorial: isMemorial ?? this.isMemorial,
      memorialDate: clearMemorialDate ? null : (memorialDate ?? this.memorialDate),
      memorialBirthdayReminder: memorialBirthdayReminder ?? this.memorialBirthdayReminder,
      memorialWalksReminder: memorialWalksReminder ?? this.memorialWalksReminder,
      memorialPhotosReminder: memorialPhotosReminder ?? this.memorialPhotosReminder,
      habitat: habitat ?? this.habitat,
      dogSizeCategory:
          clearDogSizeCategory ? null : (dogSizeCategory ?? this.dogSizeCategory),
      isSterilized: clearIsSterilized ? null : (isSterilized ?? this.isSterilized),
      microchipNumber: clearMicrochipNumber ? null : (microchipNumber ?? this.microchipNumber),
      coatColor: clearCoatColor ? null : (coatColor ?? this.coatColor),
      bodyCondition: clearBodyCondition ? null : (bodyCondition ?? this.bodyCondition),
      activityLevel: clearActivityLevel ? null : (activityLevel ?? this.activityLevel),
    );
  }
}

const samplePets = <PetProfile>[
  PetProfile(
    id: 'pet-moka',
    name: 'Moka',
    species: 'Cane',
    breed: 'Meticcio di taglia media',
    birthDateLabel: 'Mag 2021',
    sex: 'Femmina',
    weightLabel: '17,8 kg',
    medicalNote:
        'Stomaco delicato, dieta leggera e controllo periodico già pianificato.',
    healthBadge: 'Stabile',
    nextVisitLabel: 'Vaccino di richiamo tra 12 giorni',
    avatarEmoji: 'M',
    accentColor: AppIdentityColors.tintGreen,
    identityColor: AppIdentityColors.green,
  ),
  PetProfile(
    id: 'pet-oliver',
    name: 'Oliver',
    species: 'Gatto',
    breed: 'Europeo a pelo corto',
    birthDateLabel: 'Set 2019',
    sex: 'Maschio',
    weightLabel: '5,1 kg',
    medicalNote:
        'Vita in casa, toelettatura regolare e attenzione ai controlli dentali.',
    healthBadge: 'Da monitorare',
    nextVisitLabel: 'Controllo dentale la prossima settimana',
    avatarEmoji: 'O',
    accentColor: AppIdentityColors.tintAmber,
    identityColor: AppIdentityColors.amber,
  ),
  PetProfile(
    id: 'pet-rex',
    name: 'Rex',
    species: 'Rettili e anfibi',
    breed: 'Drago barbuto',
    birthDateLabel: 'Lug 2023',
    sex: 'Maschio',
    weightLabel: '420 g',
    medicalNote:
        'Muta in corso: pelle secca vicino alla coda, terrario a 38°C con lampada UVB attiva.',
    healthBadge: 'In muta',
    nextVisitLabel: 'Controllo UVB terrario tra 3 giorni',
    avatarEmoji: 'R',
    accentColor: AppIdentityColors.tintOlive,
    identityColor: AppIdentityColors.olive,
    habitat: HabitatDetails(
      lengthCm: 100,
      widthCm: 50,
      heightCm: 50,
      temperatureLabel: '28-35°C giorno, 22°C notte',
      substrate: 'Substrato per rettili, sabbia fine',
      notes: 'Lampada UVB e punto luce basking, ciotola per bagno.',
    ),
  ),
  PetProfile(
    id: 'pet-pico',
    name: 'Pico',
    species: 'Uccello',
    breed: 'Cocorita',
    birthDateLabel: 'Feb 2022',
    sex: 'Sconosciuto',
    weightLabel: '32 g',
    medicalNote: 'Piumaggio regolare, buon appetito, gabbia pulita ogni settimana.',
    healthBadge: 'Stabile',
    nextVisitLabel: 'Controllo becco e unghie tra un mese',
    avatarEmoji: 'P',
    accentColor: AppIdentityColors.tintBlue,
    identityColor: AppIdentityColors.blue,
    habitat: HabitatDetails(
      lengthCm: 60,
      widthCm: 40,
      heightCm: 60,
      substrate: 'Carta o pellet vegetale',
      notes: 'Posatoi di diverso diametro, giochi da rosicchiare, mangiatoia e abbeveratoio.',
    ),
  ),
  PetProfile(
    id: 'pet-acquario-salotto',
    name: 'Acquario del salotto',
    species: 'Pesce',
    breed: '',
    birthDateLabel: '',
    sex: 'Sconosciuto',
    weightLabel: '',
    medicalNote:
        'Filtro pulito ogni settimana, parametri dell\'acqua controllati regolarmente.',
    healthBadge: 'Stabile',
    nextVisitLabel: 'Cambio acqua tra 5 giorni',
    avatarEmoji: 'A',
    accentColor: AppIdentityColors.tintTeal,
    identityColor: AppIdentityColors.teal,
    habitat: HabitatDetails(
      lengthCm: 80,
      widthCm: 35,
      heightCm: 40,
      volumeLiters: 112,
      temperatureLabel: '24-26°C',
      substrate: 'Ghiaia fine scura',
      notes: 'Filtro esterno, riscaldatore 100W, piante vive, illuminazione LED a spettro completo.',
    ),
    aquariumStock: [
      FishStock(species: 'Guppy', maleCount: 3, femaleCount: 5),
      FishStock(species: 'Neon tetra', maleCount: 5, femaleCount: 5),
      FishStock(species: 'Corydoras', maleCount: 2, femaleCount: 2),
    ],
  ),
];
