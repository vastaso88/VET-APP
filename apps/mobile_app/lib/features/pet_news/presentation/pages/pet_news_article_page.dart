import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/atoms/animal_figure.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../pets/presentation/widgets/species_figure.dart';
import '../../domain/pet_news_item.dart';
import '../pet_news_category_label.dart';

/// Displays the headline, optional explicitly authorized summary and source
/// supplied by our news service. [PetNewsItem.extract] is the publisher's
/// name, never article text; no publisher page is fetched.
class PetNewsArticlePage extends StatelessWidget {
  const PetNewsArticlePage({super.key, required this.item});

  final PetNewsItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final uri = Uri.tryParse(item.sourceUrl);
    final original = uri != null &&
            (uri.scheme == 'https' || uri.scheme == 'http') &&
            uri.host.isNotEmpty &&
            uri.userInfo.isEmpty
        ? uri
        : null;
    final published = item.publishedAt?.toLocal();
    final source = item.extract.trim();
    final summary = item.authorizedSummary?.trim();
    final figure = SpeciesFigure.figureFor(item.species);
    final companionArt = figure == AnimalFigure.cat || figure == AnimalFigure.dog;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(title: t.petNewsTitle),
      body: SafeArea(top: false, child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.page),
        children: [
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 110,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      painter: _ArticleLandscape(
                        sky: AppColors.secondarySoft,
                        hill: AppColors.secondary,
                        foreground: AppColors.secondaryMid,
                        sun: AppColors.isDark ? AppColors.text.withValues(alpha: .72) : AppColors.surface,
                      ),
                    ),
                    Align(
                      alignment: companionArt ? const Alignment(.30, 1) : Alignment.bottomCenter,
                      child: item.species == 'Generale'
                          ? const CanvasArtwork(CanvasArt.news, size: 96)
                          : SpeciesFigure(
                              species: item.species,
                              size: 96,
                              showBackground: false,
                            ),
                    ),
                    if (companionArt)
                      const Align(alignment: Alignment(-.25, .95),
                        child: CanvasArtwork(CanvasArt.ball, size: 32)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (item.species.isNotEmpty || source.isNotEmpty || published != null)
            Wrap(
              key: const ValueKey('news-article-metadata'),
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (item.species.isNotEmpty)
                  Text(petNewsCategoryLabel(context, item.species),
                    key: const ValueKey('news-article-category'),
                    style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                if (source.isNotEmpty)
                  SelectableText(source, style: AppTextStyles.caption),
                if (published != null)
                  Text(formatAppDate(published, 'd MMM yyyy'),
                      key: const ValueKey('news-article-published'), style: AppTextStyles.caption),
              ],
            ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            header: true,
            child: Text(item.title, key: const ValueKey('news-article-title'),
                style: AppTextStyles.display),
          ),
          if (summary != null && summary.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            SelectableText(summary,
              key: const ValueKey('news-article-authorized-summary'),
              style: AppTextStyles.body),
          ],
          if (original != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(t.placesSourceLine(original.host),
                key: const ValueKey('news-article-source-host'),
                style: AppTextStyles.bodySmall),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              key: const ValueKey('news-article-original'),
              onPressed: () async {
                var opened = false;
                try {
                  opened = await launchUrl(
                    original,
                    mode: LaunchMode.externalApplication,
                    webOnlyWindowName: '_blank',
                  );
                } catch (_) {
                  // Report the valid original URL without loading it in-app.
                }
                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(original.toString())),
                  );
                }
              },
              icon: const Icon(Icons.open_in_new),
              label: Text(t.canvasReadOriginal),
            ),
          ],
        ],
      )),
    );
  }
}

/// Original decorative landscape, independent of the publisher's article
/// and media. Both light and dark colours come from the app's active theme.
class _ArticleLandscape extends CustomPainter {
  const _ArticleLandscape({
    required this.sky,
    required this.hill,
    required this.foreground,
    required this.sun,
  });

  final Color sky;
  final Color hill;
  final Color foreground;
  final Color sun;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = sky);
    canvas.drawCircle(Offset(w * .77, h * .26), h * .15, Paint()..color = sun);
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .77)
        ..quadraticBezierTo(w * .19, h * .26, w * .50, h * .68)
        ..quadraticBezierTo(w * .73, h * .36, w, h * .65)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = hill,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .95)
        ..quadraticBezierTo(w * .35, h * .68, w * .62, h * .91)
        ..quadraticBezierTo(w * .84, h * .77, w, h * .95)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = foreground,
    );
  }

  @override
  bool shouldRepaint(_ArticleLandscape oldDelegate) =>
      sky != oldDelegate.sky ||
      hill != oldDelegate.hill ||
      foreground != oldDelegate.foreground ||
      sun != oldDelegate.sun;
}
