import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/island/island_landscape.dart';
import '../../../../design_system/responsive.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../pets/data/pet_avatar_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_presence.dart';

/// The yard: the animals that have an avatar, together, each on its own business. A touch
/// on one opens its page. Without any there is no yard, and no gap where it would be.
class HomePetsYard extends StatelessWidget {
  const HomePetsYard({
    super.key,
    required this.pets,
    required this.today,
    required this.gap,
    required this.onOpen,
  });

  final List<PetProfile> pets;
  final DateTime today;

  /// What comes before it.
  final Widget gap;
  final ValueChanged<PetProfile> onOpen;

  /// More would cover one another: they take turns, a day each.
  static const atMost = 4;

  static const _height = 132.0;
  static const _ground = 50.0;

  /// How far from the lower edge each one stands: not in a row.
  static const _feet = [16.0, 9.0, 24.0, 12.0];

  /// Between the animals and the two sides.
  static const _air = 10.0;

  /// The ones of [today] among [pets], in the order they have in the app.
  @visibleForTesting
  static List<PetProfile> presentOn(DateTime today, List<PetProfile> pets) {
    if (pets.length <= atMost) return pets;
    final day = DateTime.utc(today.year, today.month, today.day)
        .difference(DateTime.utc(2026))
        .inDays;
    final turns = {for (var i = 0; i < atMost; i++) (day + i) % pets.length};
    return [
      for (final (index, pet) in pets.indexed)
        if (turns.contains(index)) pet,
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: PetAvatarStore.instance,
        builder: (context, _) {
          final present = presentOn(today, [
            for (final pet in pets)
              if (shownAvatarOf(pet) != null) pet,
          ]);
          if (present.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [gap, _yard(context, present)],
          );
        },
      );

  Widget _yard(BuildContext context, List<PetProfile> present) {
    final dark = AppColors.isDark;
    final scale = appScaleOf(context);
    // Who stands further back is painted first.
    final order = [for (var i = 0; i < present.length; i++) i]
      ..sort((a, b) => _feet[b].compareTo(_feet[a]));
    return Container(
      key: const ValueKey('home-yard'),
      height: _height * scale,
      clipBehavior: Clip.antiAlias,
      // At night the sky and the ground of a card, and the green draws the hill.
      decoration: BoxDecoration(
        color: dark ? AppColors.sky : AppBandColors.leaf,
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: LayoutBuilder(
        builder: (context, room) {
          final slot = (room.maxWidth - 2 * _air) / present.length;
          // The tail and the ball need some air beside the body.
          final side = math.min(slot * .82, 104 * scale);
          return Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IslandWave(
                  color: dark
                      ? AppColors.card
                      : Color.lerp(AppBandColors.leaf, AppColors.background, .5)!,
                  height: _ground * scale,
                  edge: dark ? AppBandColors.leaf : null,
                ),
              ),
              for (final i in order)
                Positioned(
                  key: ValueKey('home-yard-${present[i].id}'),
                  left: _air + slot * i,
                  width: slot,
                  top: 0,
                  bottom: 0,
                  child: Semantics(
                    button: true,
                    label: present[i].name,
                    excludeSemantics: true,
                    onTap: () => onOpen(present[i]),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onOpen(present[i]),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: _feet[i] * scale),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: PetPresence(
                            pet: present[i],
                            size: side / scale,
                            withBall: i == 0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
