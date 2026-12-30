import '../../../design_system/atoms/animal_figure.dart';
import 'pet_breeds.dart' show foldBreedText;
import 'pet_details.dart';

/// The drawing by the start of the stored name, for the categories that hold very
/// different animals. An animal never gets the face of another one: what is not here
/// has no drawing of its own yet.
const _names = <AnimalFigure, List<String>>{
  AnimalFigure.smallMammal: ['criceto'],
  AnimalFigure.guineaPig: ['cavia'],
  AnimalFigure.ferret: ['furetto'],
  AnimalFigure.mouse: ['ratto', 'topo'],
  AnimalFigure.gerbil: ['gerbillo'],
  AnimalFigure.hedgehog: ['riccio'],
  AnimalFigure.porcupine: ['istrice'],
  AnimalFigure.chinchilla: ['chinchilla', 'cincilla'],
  AnimalFigure.degu: ['degu'],
  AnimalFigure.squirrel: ['scoiattolo'],
  AnimalFigure.sugarGlider: ['petauro'],
  AnimalFigure.hen: ['gallina'],
  AnimalFigure.waterfowl: ['anatra', 'oca'],
  AnimalFigure.parrot: [
    'agapornis', 'amazzone', 'ara', 'cacatua', 'calopsite', 'cocorita', 'conuro', 'eclectus', //
    'inseparabile', 'lorichetto', 'pappagallino', 'pappagallo', 'parrocchetto', //
  ],
  AnimalFigure.turtle: ['testuggine', 'tartaruga'],
  AnimalFigure.snake: ['boa', 'pitone', 'serpente'],
  AnimalFigure.reptile: [
    'anolis', 'camaleonte', 'drago barbuto', 'gecko', 'geco', 'iguana', 'lucertola', 'scinco', //
    'uromastyx', 'varano', //
  ],
  AnimalFigure.frog: ['rana', 'rospo'],
  AnimalFigure.salamander: ['salamandra', 'tritone'],
  AnimalFigure.axolotl: ['axolotl'],
  AnimalFigure.horse: ['cavallo', 'pony', 'asino'],
  AnimalFigure.alpaca: ['alpaca', 'lama'],
  AnimalFigure.pig: ['maiale'],
  AnimalFigure.goat: ['capra'],
  AnimalFigure.sheep: ['pecora'],
  AnimalFigure.snail: ['lumaca', 'chiocciola'],
  AnimalFigure.tarantula: ['tarantola'],
  AnimalFigure.hermitCrab: ['granchio eremita'],
  AnimalFigure.scorpion: ['scorpione'],
  AnimalFigure.mantis: ['mantide'],
};

/// The drawing of an animal: the same in the app, in the widgets and in the
/// notifications. The neutral paw when its name ([breed]) says nothing, or names an
/// animal that has no drawing of its own. A null [breed] is no animal but its whole
/// category (a story, a filter), that has the drawing of a common one.
AnimalFigure animalFigureOf(String species, [String? breed]) => switch (petKindOf(species, breed)) {
      PetKind.dog => AnimalFigure.dog,
      PetKind.cat => AnimalFigure.cat,
      PetKind.rabbit => AnimalFigure.rabbit,
      PetKind.fish => AnimalFigure.fish,
      PetKind.bird => _named(breed) ?? AnimalFigure.bird,
      PetKind.smallMammal when breed == null => AnimalFigure.smallMammal,
      PetKind.reptile when breed == null => AnimalFigure.reptile,
      _ => _named(breed) ?? AnimalFigure.paw,
    };

AnimalFigure? _named(String? breed) {
  final name = foldBreedText(breed ?? '');
  for (final MapEntry(key: figure, value: starts) in _names.entries) {
    if (starts.any((start) => name == start || name.startsWith('$start '))) return figure;
  }
  return null;
}
