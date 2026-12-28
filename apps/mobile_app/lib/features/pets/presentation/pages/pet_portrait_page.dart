import 'package:flutter/material.dart';

import '../../../../design_system/atoms/animal_figure.dart';
import '../../../../design_system/responsive.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../domain/pet_identity_colors.dart';
import '../../domain/pet_value_labels.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/species_figure.dart';

/// Edits the existing, persisted identity colour for the pet's vector
/// portrait. Species comes from the actual profile; no separate fake species
/// or animated-avatar state is stored.
class PetPortraitPage extends StatefulWidget {
  const PetPortraitPage({
    super.key,
    required this.species,
    this.breed,
    required this.initialColor,
    this.onChoosePhoto,
  });

  final String species;
  final String? breed;
  final Color initialColor;
  /// Requests the existing parent form's photo picker; never stores a photo here.
  final VoidCallback? onChoosePhoto;

  @override
  State<PetPortraitPage> createState() => _PetPortraitPageState();
}

class _PetPortraitPageState extends State<PetPortraitPage> {
  late Color _color = widget.initialColor;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final figure = SpeciesFigure.figureFor(widget.species, widget.breed);
    // Cat and dog artwork already carries the chosen identity colour. In the
    // editor show the full portrait, not its circular list thumbnail. Other
    // species keep the ring so the chosen colour is still visible.
    final portraitUsesColor = figure == AnimalFigure.cat || figure == AnimalFigure.dog;
    final spacious = MediaQuery.sizeOf(context).width >= 360 &&
        MediaQuery.textScalerOf(context).scale(14) <= 19;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(title: t.canvasPortraitTitle),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.secondarySoft,
                borderRadius: BorderRadius.circular(AppRadii.large),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) => PetRingAvatar.draft(
                      species: widget.species,
                      breed: widget.breed,
                      color: _color,
                      showRing: !portraitUsesColor,
                      // Keep the full face prominent at normal size; retain
                      // more viewport for actual labeled choices at large text.
                      size: (constraints.maxWidth / appScaleOf(context))
                          .clamp(1.0, spacious ? 196.0 : 144.0).toDouble(),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: Text(t.petsFormSpeciesLabel, style: AppTextStyles.heading),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                ExcludeSemantics(child: Icon(Icons.pets, color: AppColors.primary)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(localizedSpeciesLabel(widget.species),
                  style: AppTextStyles.body)),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: Text(t.petsFormIdentityColor, style: AppTextStyles.heading),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final color in petIdentityColors)
                  ChoiceChip(
                    label: Text(petIdentityColorName(color, t)),
                    avatar: CircleAvatar(backgroundColor: AppIdentityColors.shown(color)),
                    selected: _color == color,
                    onSelected: (_) => setState(() => _color = color),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              key: const ValueKey('pet-portrait-use'),
              onPressed: () => Navigator.of(context).pop(_color),
              icon: const Icon(Icons.check_rounded),
              label: Text(t.canvasUsePortrait),
            ),
            if (widget.onChoosePhoto != null) ...[
              const SizedBox(height: AppSpacing.sm),
              FilledButton.tonalIcon(
                key: const ValueKey('pet-portrait-choose-photo'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.secondarySoft, foregroundColor: AppColors.text),
                onPressed: () {
                  widget.onChoosePhoto!();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.photo_outlined),
                label: Text(t.petsFormPhotoAdd),
              ),
            ],
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(t.commonCancel),
            ),
          ],
        ),
      ),
    );
  }
}
