import '../../../design_system/atoms/animal_figure.dart';
import 'pet_breeds.dart' show foldBreedText;
import 'pet_details.dart';

/// The drawing by the start of the stored name, for the categories that hold very
/// different animals. An animal never gets the face of another one: what is not
/// here, or is here with the paw, has no drawing of its own yet.
const _byName = <String, AnimalFigure>{
  'criceto': AnimalFigure.smallMammal,
  'cavia': AnimalFigure.guineaPig,
  'furetto': AnimalFigure.ferret,
  'gallina': AnimalFigure.hen,
  'anatra': AnimalFigure.paw,
  'oca': AnimalFigure.paw,
  'testuggine': AnimalFigure.turtle,
  'tartaruga': AnimalFigure.turtle,
  'boa': AnimalFigure.snake,
  'pitone': AnimalFigure.snake,
  'serpente': AnimalFigure.snake,
  'anolis': AnimalFigure.reptile,
  'camaleonte': AnimalFigure.reptile,
  'drago barbuto': AnimalFigure.reptile,
  'gecko': AnimalFigure.reptile,
  'geco': AnimalFigure.reptile,
  'iguana': AnimalFigure.reptile,
  'lucertola': AnimalFigure.reptile,
  'scinco': AnimalFigure.reptile,
  'uromastyx': AnimalFigure.reptile,
  'varano': AnimalFigure.reptile,
  'rana': AnimalFigure.frog,
  'rospo': AnimalFigure.frog,
  'cavallo': AnimalFigure.horse,
  'pony': AnimalFigure.horse,
  'asino': AnimalFigure.horse,
  'maiale': AnimalFigure.pig,
  'capra': AnimalFigure.goat,
  'pecora': AnimalFigure.sheep,
  'lumaca': AnimalFigure.snail,
  'chiocciola': AnimalFigure.snail,
};

/// The drawing of an animal: the same in the app, in the widgets and in the
/// notifications. Without a name ([breed]) it is the one that stands for the whole
/// category; the neutral paw for an animal that has no drawing of its own.
AnimalFigure animalFigureOf(String species, [String? breed]) {
  final kind = petKindOf(species, breed);
  final name = foldBreedText(breed ?? '');
  return switch (kind) {
    PetKind.dog => AnimalFigure.dog,
    PetKind.cat => AnimalFigure.cat,
    PetKind.rabbit => AnimalFigure.rabbit,
    PetKind.fish => AnimalFigure.fish,
    PetKind.bird => _named(name) ?? AnimalFigure.bird,
    PetKind.smallMammal when name.isEmpty => AnimalFigure.smallMammal,
    PetKind.reptile when name.isEmpty => AnimalFigure.reptile,
    _ => _named(name) ?? AnimalFigure.paw,
  };
}

AnimalFigure? _named(String name) {
  for (final MapEntry(key: start, value: figure) in _byName.entries) {
    if (name == start || name.startsWith('$start ')) return figure;
  }
  return null;
}
