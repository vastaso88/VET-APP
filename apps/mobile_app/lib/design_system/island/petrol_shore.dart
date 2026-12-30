import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import 'island_landscape.dart';

/// The strip of the season's landscape at the foot of a page on the brand's
/// petrol: the opening screen and the first page.
class PetrolShore extends StatelessWidget {
  const PetrolShore({super.key, required this.height});

  static const _horizon = 62.0 + _crown;

  final double height;

  /// The top of the cherry tree, over the strip: petrol on petrol for the rest.
  static const _crown = 10.0;

  @override
  Widget build(BuildContext context) => IslandLandscape(
        height: height + _crown,
        horizon: _horizon,
        shoreScale: 0.62,
        sun: AppColors.scene.scene == IslandScene.base ? const Offset(292, _horizon) : null,
        sunRadius: 22,
        sky: AppColors.brandDeep,
        far: AppColors.brandFar,
      );
}

/// A few still flakes, at Christmas: down the two margins and over the shore,
/// where nothing is written.
class PetrolFlakes extends StatelessWidget {
  const PetrolFlakes({super.key});

  /// From the left edge (from the right one when negative) and from the bottom.
  static const _margins = [(12.0, 330.0), (7.0, 214.0), (17.0, 128.0), (-9.0, 268.0), (-16.0, 150.0)];

  /// Over the shore: share of the width, and from the bottom.
  static const _overShore = [(0.36, 74.0), (0.52, 82.0), (0.67, 70.0)];

  @override
  Widget build(BuildContext context) {
    const flake = CircleAvatar(
        key: ValueKey('petrol-flake'), radius: 2, backgroundColor: AppColors.brandPaper);
    final width = MediaQuery.sizeOf(context).width;
    return ExcludeSemantics(
      child: Stack(
        children: [
          for (final (x, bottom) in _margins)
            Positioned(
                left: x < 0 ? null : x, right: x < 0 ? -x : null, bottom: bottom, child: flake),
          for (final (x, bottom) in _overShore)
            Positioned(left: width * x, bottom: bottom, child: flake),
        ],
      ),
    );
  }
}
