import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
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

    return MergeSemantics(child: Semantics(link: true, child: AppCard(
      key: const ValueKey('news-featured-card'),
      canvasStyle: CanvasCardStyle.mint,
      onTap: open,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (newsSourceLine(item).isNotEmpty) ...[
                Text(newsSourceLine(item), style: AppTextStyles.caption),
                const SizedBox(height: AppSpacing.sm),
              ],
              Text(item.title, style: AppTextStyles.display.copyWith(fontSize: 24)),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                children: [
                  Text(context.l10n.canvasReadStory,
                    key: const ValueKey('news-featured-read'),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ExcludeSemantics(child: Icon(Icons.arrow_forward_rounded,
                    size: 18, color: AppColors.primary)),
                ],
              ),
            ]),
          ),
          ExcludeSemantics(child: SizedBox(height: 106, child: Stack(fit: StackFit.expand, children: [
            CustomPaint(painter: _NewsLandscape(AppColors.secondary, AppColors.secondaryMid, AppColors.primary, AppColors.isDark ? AppColors.text.withValues(alpha: .72) : AppColors.surface)),
            Align(alignment: const Alignment(.18, 1), child: SpeciesFigure(species: item.species, size: 100, showBackground: false)),
          ]))),
        ],
      ),
    )));
  }
}

class _NewsLandscape extends CustomPainter {
  const _NewsLandscape(this.hill, this.mid, this.foreground, this.sun);
  final Color hill, mid, foreground, sun;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawCircle(Offset(w*.83,h*.24),h*.15,Paint()..color=sun);
    canvas.drawPath(Path()..moveTo(0,h*.72)..quadraticBezierTo(w*.22,h*.18,w*.52,h*.72)..quadraticBezierTo(w*.78,h*.40,w,h*.66)..lineTo(w,h)..lineTo(0,h)..close(),Paint()..color=hill);
    canvas.drawPath(Path()..moveTo(0,h*.79)..quadraticBezierTo(w*.23,h*.98,w*.55,h*.78)..quadraticBezierTo(w*.8,h*.39,w,h*.66)..lineTo(w,h)..lineTo(0,h)..close(),Paint()..color=mid);
    canvas.drawPath(Path()..moveTo(0,h*.95)..quadraticBezierTo(w*.29,h*.67,w*.53,h*.89)..quadraticBezierTo(w*.77,h,w,h*.96)..lineTo(w,h)..lineTo(0,h)..close(),Paint()..color=foreground);
  }
  @override
  bool shouldRepaint(_NewsLandscape old) => hill != old.hill || mid != old.mid || foreground != old.foreground || sun != old.sun;
}
