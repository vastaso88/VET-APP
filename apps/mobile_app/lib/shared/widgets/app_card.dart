import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_radii.dart';
import '../../design_system/tokens/app_spacing.dart';

/// The one card of the app: a round block of its own colour, no line and no
/// shadow. The ripple is painted on the card, under the text. Only what is
/// chosen, warned about or still empty has an edge.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.dashed = false,
    this.borderColor,
    this.width,
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// The chosen one among several: petrol edge, thicker.
  final bool selected;

  /// An empty place to fill ("Aggiungi"): the edge is dashed.
  final bool dashed;

  /// Only for an edge that means something (a warning).
  final Color? borderColor;

  /// `double.infinity` where the parent leaves the card its own width.
  final double? width;

  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final tappable = onTap != null || onLongPress != null;
    final content = Padding(padding: padding, child: child);
    final edge = borderColor ??
        (selected ? AppColors.primary : dashed ? AppColors.borderStrong : null);
    final side =
        edge == null ? BorderSide.none : BorderSide(color: edge, width: selected ? 2.5 : 1.5);
    final card = Material(
      color: dashed ? AppColors.background : AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.large),
        side: dashed ? BorderSide.none : side,
      ),
      clipBehavior: Clip.antiAlias,
      child: tappable
          ? InkWell(onTap: onTap, onLongPress: onLongPress, child: content)
          : content,
    );
    return Container(
      width: width,
      margin: margin,
      child: dashed
          ? CustomPaint(foregroundPainter: _DashedEdge(side.color), child: card)
          : card,
    );
  }
}

class _DashedEdge extends CustomPainter {
  const _DashedEdge(this.color);

  final Color color;

  static const _dash = 5.0;
  static const _space = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(AppRadii.large))
            .deflate(0.5),
      );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color;
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _space) {
        canvas.drawPath(metric.extractPath(at, math.min(at + _dash, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedEdge oldDelegate) => oldDelegate.color != color;
}
