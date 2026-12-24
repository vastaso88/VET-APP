import '../../../design_system/atoms/animal_figure.dart';
import '../../../design_system/tokens/scene_palettes.dart';
import '../../pets/domain/pet_details.dart';

/// The pictures of the island ready in the Android app, by name: what the home
/// screen widgets and the notifications show, where Flutter does not draw. They
/// are made by tool/android_island/make_pictures_test.dart, in day and night.

/// The scenes with their pictures. A scene that is not here yet shows the
/// neutral island ([pictureSceneOf]), so a new one can come first and its
/// pictures later. A test compares this list with the files.
const pictureScenes = {
  'base',
  'spring',
  'autumn',
  'winter',
  'christmas',
  'christmas_in_summer',
  'new_year',
  'new_year_in_summer',
  'easter',
  'easter_in_autumn',
  'halloween',
  'halloween_in_spring',
};

/// The name of [value] in the resources: small letters and underscores only.
String resourceName(Enum value) =>
    value.name.replaceAllMapped(RegExp('[A-Z]'), (match) => '_${match[0]!.toLowerCase()}');

/// The scene whose pictures stand for [scene].
String pictureSceneOf(IslandScene scene) {
  final name = resourceName(scene);
  return pictureScenes.contains(name) ? name : resourceName(IslandScene.base);
}

/// The strip of landscape of an opened notification.
String stripPictureOf(IslandScene scene) => 'isola_strip_${pictureSceneOf(scene)}';

/// The drawn figure of an animal's kind, never its photo.
String facePictureOf(AnimalFigure figure) => 'isola_face_${resourceName(figure)}';

/// The figure of a kind of animal: the same choice as SpeciesFigure.
AnimalFigure animalFigureOf(String species, [String? breed]) => switch (petKindOf(species, breed)) {
      PetKind.dog => AnimalFigure.dog,
      PetKind.cat => AnimalFigure.cat,
      PetKind.rabbit => AnimalFigure.rabbit,
      PetKind.smallMammal => AnimalFigure.smallMammal,
      PetKind.bird => AnimalFigure.bird,
      PetKind.reptile => AnimalFigure.reptile,
      PetKind.fish => AnimalFigure.fish,
      _ => AnimalFigure.paw,
    };
