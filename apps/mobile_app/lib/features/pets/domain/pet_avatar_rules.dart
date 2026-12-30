import '../../../design_system/atoms/animal_figure.dart';
import '../../../design_system/avatar/avatar_motion.dart';
import '../../../design_system/avatar/avatar_spec.dart';
import 'pet_details.dart';
import 'pet_figure.dart';
import 'pet_models.dart';

/// What the profile says about the avatar of an animal. Nothing goes the other way:
/// an avatar never writes into the profile, let alone into its health data.

/// The avatar an animal can have; null when there is no drawing for it, and it keeps
/// its photo or the figure of its species. A rodent has a [body] of its own: a guinea
/// pig cannot be drawn as a hamster.
({AvatarSpecies species, String? body})? avatarKindOf(String species, String? breed) =>
    switch (animalFigureOf(species, breed ?? '')) {
      AnimalFigure.dog => (species: AvatarSpecies.dog, body: null),
      AnimalFigure.cat => (species: AvatarSpecies.cat, body: null),
      AnimalFigure.rabbit => (species: AvatarSpecies.rabbit, body: null),
      AnimalFigure.smallMammal => (species: AvatarSpecies.rodent, body: 'hamster'),
      AnimalFigure.guineaPig => (species: AvatarSpecies.rodent, body: 'cavy'),
      AnimalFigure.mouse => (species: AvatarSpecies.rodent, body: 'mouse'),
      _ => null,
    };

/// Whether [avatar] is still of the animal of the profile, whose species can change.
bool avatarFits(AvatarSpec avatar, String species, String? breed) {
  final kind = avatarKindOf(species, breed);
  return kind != null &&
      kind.species == avatar.species &&
      (kind.body == null || kind.body == avatar.body);
}

/// The drawing to start from: the species and, when the owner gave it, the size.
/// Coat and marks are not guessed. Null when the animal has no avatar.
AvatarSpec? startingAvatarOf(PetProfile pet) {
  final kind = avatarKindOf(pet.species, pet.breed);
  if (kind == null) return null;
  final plain = AvatarSpec.plain(kind.species, body: kind.body);
  if (!speciesHasSize(pet.species)) return plain;
  // A small dog has a larger head for its body.
  return switch (pet.dogSizeCategory) {
    'Toy' => plain.copyWith(height: 90, width: 92, headSize: 110),
    'Piccola' => plain.copyWith(height: 94, width: 96, headSize: 105),
    'Grande' => plain.copyWith(height: 105, width: 104, headSize: 96),
    'Gigante' => plain.copyWith(height: 110, width: 108, headSize: 92),
    _ => plain,
  };
}

/// How lively the avatar is, from the activity level of the profile.
AvatarTemperament avatarTemperamentOf(PetProfile pet) => switch (pet.activityLevel) {
      'sedentary' => AvatarTemperament.tranquil,
      'active' => AvatarTemperament.lively,
      _ => AvatarTemperament.curious,
    };
