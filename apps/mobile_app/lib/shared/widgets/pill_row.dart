import 'package:flutter/material.dart';

/// Filter pills on one row that scrolls sideways. As tall as its pills (48 px
/// to touch at least, see MinTapTarget): large text is never cut by a fixed
/// height. [children] carry their own spacing.
class PillRow extends StatelessWidget {
  const PillRow({super.key, required this.children, this.padding, this.bleeds = false});

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  /// The pills go on to the edge of the screen instead of being cut at the
  /// margin of the page.
  final bool bleeds;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      clipBehavior: bleeds ? Clip.none : Clip.hardEdge,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(children: children),
      ),
    );
  }
}
