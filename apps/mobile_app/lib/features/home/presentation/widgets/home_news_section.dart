import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/animal_figure.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../pet_news/data/pet_news_repository.dart';
import '../../../pet_news/domain/pet_news_item.dart';
import '../../../pet_news/presentation/widgets/did_you_know_card.dart';
import '../../domain/home_curiosities.dart';
import '../../../pet_news/presentation/pages/news_feed_page.dart' show petNewsCategoryLabel;
import '../../../pets/presentation/widgets/species_figure.dart';
import 'home_dashboard_primitives.dart';
import 'home_surface.dart';

/// "Curiosità per i tuoi animali": the stories, as cards swiped sideways, and the
/// «Lo sapevi?» cards for the animals that have few of them.
class HomeNewsSection extends StatelessWidget {
  const HomeNewsSection({
    super.key,
    required this.news,
    required this.onRetry,
    required this.onOpen,
    required this.onMore,
  });

  final Future<HomeCuriosities> news;
  final VoidCallback onRetry;
  final ValueChanged<PetNewsItem> onOpen;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardSectionHeader(title: context.l10n.homeNewsTitle),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<HomeCuriosities>(
          future: news,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const HomeSectionLoader();
            }

            final curiosities = snapshot.data ?? const HomeCuriosities();
            Widget notice() {
              final served = petNewsEditionServed();
              return HomeSectionNotice(
                // Edition without feeds yet: say so instead of "try later".
                text: Text(
                  served ? context.l10n.homeNewsUnavailable : context.l10n.petNewsEmptyLocal,
                  style: AppTextStyles.bodySmall,
                ),
                action: served
                    ? TextButton.icon(
                        key: const ValueKey('home-news-retry'),
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(context.l10n.commonRetry),
                      )
                    : null,
              );
            }

            if (curiosities.isEmpty) return notice();

            Widget story(PetNewsItem item) => HomeNewsCard(item: item, onTap: () => onOpen(item));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeNewsCarousel(
                  cards: [
                    ...curiosities.own.map(story),
                    for (final card in curiosities.didYouKnow) DidYouKnowTile.tall(card: card),
                    ...curiosities.others.map(story),
                  ],
                ),
                // Our cards are there without a connection too; the stories can be asked again.
                if (!curiosities.hasNews) ...[const SizedBox(height: AppSpacing.md), notice()],
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  key: const ValueKey('home-news-more'),
                  onPressed: onMore,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.secondary),
                  ),
                  child: Text(context.l10n.homeNewsMore, textAlign: TextAlign.center),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The cards side by side, swiped one at a time, with the next one peeking in
/// and a dot per card under them.
class HomeNewsCarousel extends StatefulWidget {
  const HomeNewsCarousel({super.key, required this.cards});

  final List<Widget> cards;

  /// Width of a card when the page has room for it.
  static const cardWidth = 280.0;

  /// Room between two cards.
  static const gap = AppSpacing.md;

  /// Height of the card, so that a title of three lines and the source of two
  /// fit at the text size in use.
  static double heightOf(BuildContext context) {
    final text = MediaQuery.textScalerOf(context);
    return HomeNewsCard.tintHeight +
        2 * AppSpacing.md +
        text.scale(13) * 1.3 +
        AppSpacing.xs +
        text.scale(17) * 1.25 * 3 +
        AppSpacing.sm +
        text.scale(13) * 1.35 * 2 +
        AppSpacing.sm;
  }

  @override
  State<HomeNewsCarousel> createState() => _HomeNewsCarouselState();
}

class _HomeNewsCarouselState extends State<HomeNewsCarousel> {
  PageController? _controller;
  double? _fraction;
  int _page = 0;

  /// One controller per share of the width a card takes; the one it replaces
  /// is let go after the frame that stops using it.
  PageController _controllerFor(double fraction) {
    final current = _controller;
    if (current != null && _fraction == fraction) return current;
    _fraction = fraction;
    final next = PageController(viewportFraction: fraction, initialPage: _page);
    _controller = next;
    if (current != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => current.dispose());
    }
    return next;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.cards;
    final height = HomeNewsCarousel.heightOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxWidth;
            final card = math.min(HomeNewsCarousel.cardWidth, available * 0.84);
            final fraction = ((card + HomeNewsCarousel.gap) / available).clamp(0.05, 1.0);
            return SizedBox(
              height: height,
              child: NotificationListener<ScrollUpdateNotification>(
                // The dot of the card at the start; at the end of the row (on a
                // wide page several cards fit) the last one, so it can light too.
                onNotification: (note) {
                  final metrics = note.metrics;
                  if (metrics.axis != Axis.horizontal) return false;
                  final pageWidth = metrics.viewportDimension * fraction;
                  final page = metrics.pixels >= metrics.maxScrollExtent - 0.5 && metrics.pixels > 0
                      ? items.length - 1
                      : (metrics.pixels / pageWidth).round().clamp(0, items.length - 1);
                  if (page != _page) setState(() => _page = page);
                  return false;
                },
                child: PageView.builder(
                  key: const ValueKey('home-news-cards'),
                  controller: _controllerFor(fraction),
                  padEnds: false,
                  clipBehavior: Clip.none,
                  itemCount: items.length,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: HomeNewsCarousel.gap),
                    child: items[i],
                  ),
                ),
              ),
            );
          },
        ),
        if (items.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          ExcludeSemantics(
            child: Row(
              key: const ValueKey('home-news-dots'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < items.length; i++)
                  AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    width: i == _page ? 18 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _page ? AppColors.primary : AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// One story as a card: the species' colour and figure on top, then whose it
/// is, the title, and at the bottom always where it comes from (and when).
class HomeNewsCard extends StatelessWidget {
  const HomeNewsCard({super.key, required this.item, required this.onTap});

  final PetNewsItem item;
  final VoidCallback onTap;

  /// Height of the coloured top.
  static const tintHeight = 84.0;

  @override
  Widget build(BuildContext context) {
    final figure = SpeciesFigure.figureFor(item.species);
    final (:ground, :ink) = SpeciesFigure.colorsOf(figure);
    final source = newsSourceLine(item);
    return MergeSemantics(
      child: Semantics(
        link: true,
        child: AppCard(
          onTap: onTap,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: const ValueKey('home-news-tint'),
                height: tintHeight,
                color: ground,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    AnimalFigureIcon(
                      figure,
                      size: 56,
                      color: ink,
                      accent: AppColors.warningStrong,
                    ),
                    const Spacer(),
                    Icon(Icons.open_in_new_rounded, size: 20, color: ink),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        petNewsCategoryLabel(context, item.species),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 13,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.title.copyWith(fontSize: 17, height: 1.25),
                        ),
                      ),
                      if (source.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          source,
                          key: const ValueKey('home-news-source'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(fontSize: 13, height: 1.35),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One story: whose it is (figure), its title in full, where it comes from and
/// the sign that it opens outside the app. The rows of the news page.
class HomeNewsRow extends StatelessWidget {
  const HomeNewsRow({super.key, required this.item, required this.onTap});

  final PetNewsItem item;
  final VoidCallback onTap;

  static const _figureSize = 44.0;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        link: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SpeciesFigure(species: item.species, size: _figureSize),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.title.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              newsSourceLine(item),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(fontSize: 13),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Icon(
                            Icons.open_in_new_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Fonte · 25 nov"; whichever of the two is missing is left out. The date
/// never breaks in two: on a narrow phone it goes whole to the second line.
String newsSourceLine(PetNewsItem item) {
  final published = item.publishedAt?.toLocal();
  return [
    if (item.extract.trim().isNotEmpty) item.extract.trim(),
    if (published != null) formatAppDate(published, 'd MMM').replaceAll(' ', _noBreak),
  ].join(' ·$_noBreak');
}

const _noBreak = ' ';
