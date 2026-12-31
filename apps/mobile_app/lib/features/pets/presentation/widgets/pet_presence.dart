import 'package:flutter/material.dart';

import '../../../../design_system/avatar/avatar_motion.dart';
import '../../../../design_system/avatar/avatar_spec.dart';
import '../../../../design_system/avatar/avatar_widgets.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../data/pet_avatar_store.dart';
import '../../domain/pet_avatar_rules.dart';
import '../../domain/pet_models.dart';
import 'pet_avatar.dart';

/// The avatar that is the face of [pet] in the app; null when it has its photo or figure.
AvatarSpec? shownAvatarOf(PetProfile pet) {
  final avatar = PetAvatarStore.instance.of(pet.id);
  return !pet.isMemorial &&
          avatar != null &&
          avatar.shown &&
          avatarFits(avatar.spec, pet.species, pet.breed)
      ? avatar.spec
      : null;
}

/// The animal where a page gives it room: its avatar, whole, that lives there with its
/// feet on the lower edge. Without an avatar to show, and always in Ricordi, its face in
/// the ring ([PetRingAvatar]), that takes the same room.
class PetPresence extends StatefulWidget {
  const PetPresence({
    super.key,
    required this.pet,
    required this.size,
    this.moving = true,
    this.festive = false,
    this.withBall = false,
    this.folded = 0,
  });

  final PetProfile pet;

  /// Of the [PetRingAvatar] it stands in for.
  final double size;

  /// False where many animals together would be too much: it stands still.
  final bool moving;

  /// At its party: it leaps and rolls, and never sleeps.
  final bool festive;

  /// There is room on its left for a ball to roll in and out.
  final bool withBall;

  /// From 0 to 1, how much the room for it has closed: it leaves the place to the ring.
  final double folded;

  @override
  State<PetPresence> createState() => _PetPresenceState();
}

class _PetPresenceState extends State<PetPresence> {
  late final _director = AvatarDirector(
    null,
    widget.festive
        ? AvatarDirector.cheerful
        : {...AvatarDirector.inPlace, if (widget.withBall) AvatarAction.play},
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: PetAvatarStore.instance,
        builder: (context, _) {
          final pet = widget.pet;
          final store = PetAvatarStore.instance;
          final avatar = shownAvatarOf(pet);
          final ring = PetRingAvatar(pet: pet, size: widget.size);
          if (avatar == null) return ring;
          final whole = (1 - widget.folded * 2.5).clamp(0.0, 1.0);
          final face = ((widget.folded - .4) / .4).clamp(0.0, 1.0);
          final room = petRingAvatarExtent(context, widget.size);
          return SizedBox.square(
            dimension: room,
            child: Stack(
              clipBehavior: Clip.none,
              fit: StackFit.expand,
              children: [
                if (whole > 0)
                  Opacity(
                    opacity: whole,
                    child: Padding(
                      // Its leaps stay inside the words written around it.
                      padding: widget.festive
                          ? EdgeInsets.fromLTRB(room * .06, 0, room * .06, room * .1)
                          : EdgeInsets.zero,
                      child: AvatarRunner(
                        avatar,
                        standing: true,
                        moving: widget.moving &&
                            !store.still &&
                            !MediaQuery.disableAnimationsOf(context),
                        temperament: avatarTemperamentOf(pet),
                        director: _director,
                        // At night the grounds are as dark as a dark coat.
                        border: AppColors.isDark ? AppColors.text : null,
                      ),
                    ),
                  ),
                if (face > 0) Opacity(opacity: face, child: ring),
              ],
            ),
          );
        },
      );
}
