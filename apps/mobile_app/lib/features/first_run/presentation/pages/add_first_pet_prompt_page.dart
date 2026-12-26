import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../pets/presentation/widgets/species_figure.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../pets/presentation/pet_create_refused_message.dart';

/// Last step of the first-run flow: an optional, skippable nudge to add the
/// first pet right away instead of landing on an empty home. Pops as soon
/// as the owner either creates a pet or explicitly skips.
class AddFirstPetPromptPage extends StatelessWidget {
  const AddFirstPetPromptPage({super.key});

  Future<void> _addPet(BuildContext context) async {
    await openPetCreateChecked(context);
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.xxl, AppSpacing.page, AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: ExcludeSemantics(child: SpeciesFigure(
                    species: 'Gatto', size: 112, showBackground: false,
                    portraitTone: AppColors.primary,
                  ))),
                  const SizedBox(height: AppSpacing.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      context.l10n.firstRunAddPetTitle,
                      style: AppTextStyles.display.copyWith(fontSize: 30),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    context.l10n.firstRunAddPetBody,
                    style: AppTextStyles.body,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: () => _addPet(context),
                    child: Text(context.l10n.firstRunAddPetNow, textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondarySoft,
                      foregroundColor: AppColors.text,
                      side: BorderSide(color: AppColors.borderStrong),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(context.l10n.firstRunAddPetLater, textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
