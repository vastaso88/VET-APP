import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../application/arrived_notices.dart';

/// [child] with the red mark on its corner while something there waits for the owner:
/// with how many, or a dot alone on a single thing ([dot]). It takes no room.
class NoticeMarked extends StatelessWidget {
  const NoticeMarked({
    super.key,
    required this.count,
    required this.child,
    this.dot = false,
    this.offset = const Offset(12, -5),
  });

  final int Function(ArrivedNotices notices) count;
  final Widget child;
  final bool dot;

  /// How far out of the top right corner.
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ArrivedNotices.instance,
      child: child,
      builder: (context, child) {
        final count = this.count(ArrivedNotices.instance);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            child!,
            if (count > 0)
              Positioned(
                top: offset.dy,
                right: -offset.dx,
                child: IgnorePointer(child: NoticeMark(count: count, dot: dot)),
              ),
          ],
        );
      },
    );
  }
}

class NoticeMark extends StatelessWidget {
  const NoticeMark({super.key, required this.count, this.dot = false});

  final int count;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    // A ring of the ground around it: it stands out on any colour.
    final decoration = BoxDecoration(
      color: AppColors.danger,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: AppColors.background, width: 1.5),
    );
    return Semantics(
      label: context.l10n.noticesWaiting(count),
      excludeSemantics: true,
      child: dot
          ? Container(width: 13, height: 13, decoration: decoration)
          : Container(
              constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: decoration,
              child: Text(
                count > 9 ? '9+' : '$count',
                textScaler: TextScaler.noScaling,
                style: AppTextStyles.label.copyWith(
                  fontSize: 11.5,
                  height: 1.1,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w800,
                  color: AppColors.background,
                ),
              ),
            ),
    );
  }
}
