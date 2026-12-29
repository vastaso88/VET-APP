import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../shared/widgets/quokka_logo.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../account/presentation/widgets/account_page_scaffold.dart';

/// Shown at registration when the date of birth is under the minimum age.
/// No account was created and nothing was sent or saved: the date was only
/// compared on the phone.
class UnderageNoticePage extends StatelessWidget {
  const UnderageNoticePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AccountPageScaffold(
      title: '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.lg),
          const Center(child: QuokkaHeadRound(
            key: ValueKey('underage-brand'), size: 96,
          )),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(l10n.ageClosedTitle,
                textAlign: TextAlign.center, style: AppTextStyles.heading),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.ageUnderageBody, textAlign: TextAlign.center, style: AppTextStyles.body.copyWith(color: AppColors.text)),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }
}
