import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/animal_figure.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../pets/presentation/widgets/species_figure.dart';
import '../../domain/did_you_know.dart';
import 'did_you_know_sheet.dart';

/// A «Lo sapevi?» card: its own colour, its label, the animal it speaks of and who says it;
/// never a date (a story has one: this is always true). A tap opens the whole note.
class DidYouKnowTile extends StatelessWidget {
  /// A row of the news page.
  const DidYouKnowTile({super.key, required this.card}) : tall = false;

  /// A card of Home's carousel, as tall as a story's.
  const DidYouKnowTile.tall({super.key, required this.card}) : tall = true;

  final DidYouKnowCard card;
  final bool tall;

  /// Of Home's coloured top, as a story's (HomeNewsCard.tintHeight).
  static const _topHeight = 84.0;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: AppColors.infoSoft,
          borderRadius: BorderRadius.circular(AppRadii.large),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => unawaited(showDidYouKnowSheet(context, card)),
            child: tall ? _tall(context) : _row(context),
          ),
        ),
      ),
    );
  }

  Widget _figure(double size) => AnimalFigureIcon(
        SpeciesFigure.figureFor(card.category, card.animal == 'rabbit' ? 'coniglio' : null),
        size: size,
        color: AppColors.infoStrong,
        accent: AppColors.warningStrong,
      );

  Widget _title({required double size}) => Text(
        card.title,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.title.copyWith(fontSize: size, height: 1.25),
      );

  Widget _source() => Text(
        '${card.animalName} · ${card.source.publisher}',
        key: const ValueKey('did-you-know-source'),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.bodySmall.copyWith(
          fontSize: 13,
          height: 1.35,
          color: AppColors.text,
        ),
      );

  Widget _tall(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _topHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  _figure(56),
                  const Spacer(),
                  Icon(Icons.lightbulb_outline_rounded, size: 24, color: AppColors.infoStrong),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DidYouKnowLabel(),
                  const SizedBox(height: AppSpacing.xs),
                  Expanded(child: _title(size: 17)),
                  const SizedBox(height: AppSpacing.sm),
                  _source(),
                ],
              ),
            ),
          ),
        ],
      );

  Widget _row(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 44, height: 44, child: Center(child: _figure(40))),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DidYouKnowLabel(),
                  const SizedBox(height: AppSpacing.xs),
                  _title(size: 15),
                  const SizedBox(height: 6),
                  _source(),
                ],
              ),
            ),
          ],
        ),
      );
}

/// «Lo sapevi?», on a [AppColors.infoSoft] ground.
class DidYouKnowLabel extends StatelessWidget {
  const DidYouKnowLabel({super.key});

  @override
  Widget build(BuildContext context) => Text(
        context.l10n.didYouKnowLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.bodySmall.copyWith(
          fontSize: 13,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: AppColors.infoStrong,
        ),
      );
}
