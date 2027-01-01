import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import 'home_header_band.dart';

/// Today, one line for each mark on the arc: the time and what, with its note in small.
/// Nothing else (owner, 31 December 2026); a tap outside closes it.
Future<void> showHomeDayPopup(BuildContext context, List<HomeArcEvent> events) => showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        key: const ValueKey('home-day-popup'),
        backgroundColor: AppColors.surface,
        child: Semantics(
          label: context.l10n.homeArcLabel,
          container: true,
          explicitChildNodes: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, event) in events.indexed) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.md),
                    _Line(event),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

class _Line extends StatelessWidget {
  const _Line(this.event);

  final HomeArcEvent event;

  @override
  Widget build(BuildContext context) {
    final note = event.note.trim();
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: '${event.time}  ',
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w800),
              children: [
                TextSpan(
                  text: event.title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          if (note.isNotEmpty)
            Text(note, style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText)),
        ],
      ),
    );
  }
}
