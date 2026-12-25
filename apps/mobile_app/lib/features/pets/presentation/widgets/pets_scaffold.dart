import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../shared/widgets/content_width.dart';
import '../../../../shared/widgets/page_header.dart';

/// Frame of the pages about the animals: the header of every page and the body
/// within the one margin.
class PetsScaffold extends StatelessWidget {
  const PetsScaffold({
    required this.title,
    required this.body,
    super.key,
    this.subtitle,
    this.actions,
    this.onBack,
    this.badge,
    this.portrait,
    this.wide = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final VoidCallback? onBack;
  final Widget body;

  /// A grid of pictures uses the whole of a wide screen; anything else keeps to
  /// [ContentWidth].
  final bool wide;

  /// Beside the back arrow: the [PetRingAvatar] of the pet the page is about.
  final Widget? badge;

  /// The animal large in front of the sun, in place of [badge]: its own page.
  final Widget? portrait;

  @override
  Widget build(BuildContext context) {
    final portrait = this.portrait;
    return Scaffold(
      appBar: PageHeader(
        title: title,
        subtitle: subtitle,
        actions: actions ?? const [],
        badge: portrait == null ? badge : null,
        portrait: portrait,
        ground: portrait == null ? HeaderGround.sky : HeaderGround.island,
        onBack: onBack,
        showBack: onBack != null,
        // A page of the bar at the bottom: no arrow, no animal.
        root: onBack == null && badge == null,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.md,
          ),
          child: wide ? body : ContentWidth(child: body),
        ),
      ),
    );
  }
}
