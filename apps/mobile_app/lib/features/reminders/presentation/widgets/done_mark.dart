import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../l10n/l10n.dart';

/// The circle beside an activity: empty while it is to be done, full with a tick
/// once done. The same in Home and in the reminders list.
class ReminderDoneMark extends StatelessWidget {
  const ReminderDoneMark({super.key, required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? AppColors.primary : null,
          border: done ? null : Border.all(color: AppColors.text, width: 2.5),
        ),
        child: done
            ? Icon(Icons.check_rounded,
                size: 18, color: AppColors.onPrimary, semanticLabel: context.l10n.homeNowDone)
            : null,
      );
}
