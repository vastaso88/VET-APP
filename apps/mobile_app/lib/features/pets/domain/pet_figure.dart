import '../../../design_system/atoms/animal_figure.dart';
import 'pet_details.dart';

/// The drawing of an animal: the same in the app, in the widgets and in the
/// notifications. The neutral paw when we cannot tell which animal it is.
AnimalFigure animalFigureOf(String species, [String? breed]) => switch (petKindOf(species, breed)) {
      PetKind.dog => AnimalFigure.dog,
      PetKind.cat => AnimalFigure.cat,
      PetKind.rabbit => AnimalFigure.rabbit,
      PetKind.smallMammal => AnimalFigure.smallMammal,
      PetKind.bird => AnimalFigure.bird,
      PetKind.reptile => isShelledReptile(breed) ? AnimalFigure.turtle : AnimalFigure.reptile,
      PetKind.fish => AnimalFigure.fish,
      PetKind.amphibian => AnimalFigure.amphibian,
      PetKind.largeMammal => AnimalFigure.largeMammal,
      PetKind.invertebrate => AnimalFigure.invertebrate,
      PetKind.unknown => AnimalFigure.paw,
    };
