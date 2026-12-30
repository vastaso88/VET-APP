import 'package:flutter/material.dart';

import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_radii.dart';
import '../../design_system/tokens/app_text_styles.dart';
import '../../l10n/l10n.dart';

/// The «i» beside a title or a switch: an explanation most people do not need,
/// one tap away (a Tooltip alone would ask a phone for a long press).
class InfoButton extends StatelessWidget {
  const InfoButton({super.key, required this.about, required this.text});

  /// What the explanation is about: the title of the window, and what the
  /// screen reader says to tell one «i» from another.
  final String about;

  final String text;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: '${context.l10n.commonMoreInfo}: $about',
      icon: Icon(Icons.info_outline_rounded, size: 20, color: AppColors.mutedText),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.large)),
          // Large text on a small phone: it scrolls instead of being cut.
          scrollable: true,
          title: Text(about, style: AppTextStyles.title),
          content: Text(text, style: AppTextStyles.body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(dialogContext.l10n.commonClose),
            ),
          ],
        ),
      ),
    );
  }
}
