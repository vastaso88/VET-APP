import 'dart:ui';

import 'avatar_coat.dart';
import 'avatar_face.dart';
import 'avatar_motion.dart';
import 'avatar_profile.dart';
import 'avatar_scene.dart';
import 'avatar_small.dart';
import 'avatar_spec.dart';

/// The whole animal, that takes any [AvatarPose]. Every pose starts from the resting
/// drawing: going back and forth, or changing the coat, leaves no trace.
abstract class AvatarFigure {
  factory AvatarFigure(AvatarSpec spec) =>
      spec.species.isSmall ? SmallAvatarFigure(spec) : ProfileAvatarFigure(spec);

  AvatarDrawing get drawing;

  void pose(AvatarPose pose);
}

/// The face alone, still, for a disc [side] wide.
AvatarDrawing avatarPortrait(AvatarSpec spec, double side) {
  final few = side <= avatarSmallSide;
  if (spec.species.isSmall) return smallAvatarPortrait(spec, few: few);
  final dog = spec.species == AvatarSpecies.dog;
  final box = dog ? (few ? 272.0 : 288.0) : (few ? 233.0 : 255.0);
  return AvatarDrawing(
    AvatarFace(spec, few: few).node,
    Rect.fromCenter(center: Offset(0, dog ? -4 : -14), width: box, height: box),
  );
}
