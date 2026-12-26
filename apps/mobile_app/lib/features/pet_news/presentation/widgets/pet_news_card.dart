import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../home/presentation/widgets/home_news_section.dart';
import '../../../pets/presentation/widgets/species_figure.dart';
import '../../domain/pet_news_item.dart';
import '../pages/pet_news_article_page.dart';

/// Real feed content only: first article is a larger illustrated card,
/// subsequent ones use the compact native row. Publisher metadata comes
/// from the item and illustration from our own species artwork.
class PetNewsCard extends StatelessWidget {
  const PetNewsCard({super.key, required this.item, this.featured = false});

  final PetNewsItem item;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    void open() => Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PetNewsArticlePage(item: item),
    ));

    if (!featured) {
      return Column(
        children: [
          HomeNewsRow(item: item, onTap: open),
          Divider(height: 1, color: AppColors.border),
        ],
      );
    }

    return AppCard(
      canvasStyle: CanvasCardStyle.mint,
      onTap: open,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (newsSourceLine(item).isNotEmpty) ...[
            Text(newsSourceLine(item), style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(item.title, style: AppTextStyles.display.copyWith(fontSize: 24)),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: ExcludeSemantics(
              child: Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
            ),
          ),
          Center(
            child: ExcludeSemantics(
              child: SpeciesFigure(species: item.species, size: 96, showBackground: false),
            ),
          ),
        ],
      ),
    );
  }
}
