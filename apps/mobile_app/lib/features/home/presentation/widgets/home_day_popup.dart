import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../reminders/domain/course_doses.dart';
import 'home_header_band.dart';

/// Today, one line for each mark on the arc: the time and what, where it stands (owner,
/// 2 January 2027) and its note in small. Nothing else; a tap outside closes it, one on a
/// dose opens it.
Future<void> showHomeDayPopup(BuildContext context, List<HomeArcEvent> events,
        {ValueChanged<CourseDose>? onOpenDose}) =>
    showDialog<void>(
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
                    if (event.dose case final dose? when onOpenDose != null)
                      InkWell(
                        key: ValueKey('home-day-dose-${dose.key}'),
                        onTap: () {
                          Navigator.of(context).pop();
                          onOpenDose(dose);
                        },
                        child: _Line(event),
                      )
                    else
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
          if (event.state.isNotEmpty)
            Row(
              children: [
                if (event.done) ...[
                  Icon(Icons.check_circle_rounded, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                ],
                Flexible(child: Text(event.state, style: AppTextStyles.bodySmall)),
              ],
            ),
          if (note.isNotEmpty)
            Text(note, style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText)),
        ],
      ),
    );
  }
}
