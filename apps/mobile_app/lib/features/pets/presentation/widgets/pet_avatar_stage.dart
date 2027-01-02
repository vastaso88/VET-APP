import 'package:flutter/material.dart';

import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../design_system/avatar/avatar_motion.dart';
import '../../../../design_system/avatar/avatar_spec.dart';
import '../../../../design_system/avatar/avatar_widgets.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../data/pet_avatar_store.dart';

/// Where the avatar of an animal lives, with the button that stops it. Stopped, it
/// stays so on every page and the next times too. With the phone set to less movement
/// it starts still, and moves only when asked to here.
class PetAvatarStage extends StatefulWidget {
  const PetAvatarStage({
    super.key,
    required this.spec,
    required this.name,
    required this.temperament,
    required this.height,
  });

  final AvatarSpec spec;
  final String name;
  final AvatarTemperament temperament;
  final double height;

  @override
  State<PetAvatarStage> createState() => _PetAvatarStageState();
}

class _PetAvatarStageState extends State<PetAvatarStage> {
  bool _askedToMove = false;

  @override
  Widget build(BuildContext context) {
    final calm = MediaQuery.disableAnimationsOf(context);
    return ListenableBuilder(
      listenable: PetAvatarStore.instance,
      builder: (context, _) {
        final moving = calm ? _askedToMove : !PetAvatarStore.instance.still;
        return Container(
          height: widget.height,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: avatarGroundOf(widget.spec),
            borderRadius: BorderRadius.circular(AppRadii.large),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  image: true,
                  label: context.l10n.petAvatarOf(widget.name),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: AvatarRunner(
                      widget.spec,
                      moving: moving,
                      temperament: widget.temperament,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: AppSpacing.xs,
                top: AppSpacing.xs,
                child: OutlineIconButton(
                  icon: moving ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  tooltip:
                      moving ? context.l10n.petAvatarPause : context.l10n.petAvatarPlay,
                  onPressed: () => calm
                      ? setState(() => _askedToMove = !moving)
                      : PetAvatarStore.instance.setStill(moving),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
