import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../pet_news/data/pet_news_repository.dart';
import '../../../pet_news/domain/pet_news_item.dart';
import '../../../pet_news/presentation/pages/news_feed_page.dart' show petNewsCategoryLabel;
import '../../../pets/presentation/widgets/species_figure.dart';
import 'home_surface.dart';

/// "Curiosità per i tuoi animali": the four stories, as cards swiped sideways.
class HomeNewsSection extends StatelessWidget {
  const HomeNewsSection({
    super.key,
    required this.news,
    required this.onRetry,
    required this.onOpen,
    required this.onMore,
    this.dense = false,
  });

  final Future<List<PetNewsItem>> news;
  final VoidCallback onRetry;
  final ValueChanged<PetNewsItem> onOpen;
  final VoidCallback onMore;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children:[
          Expanded(child:Text(context.l10n.canvasDiscover,style:AppTextStyles.heading)),
          TextButton(key:const ValueKey('home-news-more'),onPressed:onMore,child:Text(context.l10n.petNewsTitle)),
        ]),
        SizedBox(height:dense?4:8),
        FutureBuilder<List<PetNewsItem>>(
          future: news,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const HomeSectionLoader();
            }

            final items = snapshot.data ?? const <PetNewsItem>[];
            if (items.isEmpty) {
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

            return HomeNewsCarousel(items: items, onOpen: onOpen, dense: dense);
          },
        ),
      ],
    );
  }
}

/// The stories side by side, swiped one card at a time, with the next one
/// peeking in and a dot per story under them.
class HomeNewsCarousel extends StatefulWidget {
  const HomeNewsCarousel({super.key, required this.items, required this.onOpen, this.dense = false});

  final List<PetNewsItem> items;
  final ValueChanged<PetNewsItem> onOpen;
  final bool dense;

  /// Width of a card when the page has room for it.
  static const cardWidth = 350.0;

  /// Room between two cards.
  static const gap = AppSpacing.md;

  /// Fit the actual title, category and source of every story; short cards
  /// don't need the space for three maximum-length lines of every field.
  static double heightOf(BuildContext context, List<PetNewsItem> items, double width, {bool dense = false}) {
    final text = MediaQuery.textScalerOf(context);
    final padding = dense ? 8.0 : 14.0;
    final figureSize = dense ? 55.0 : 65.0;
    final textWidth = math.max(1.0, width - 2 * padding - 8 - figureSize);
    double measure(String value, TextStyle style, int lines) {
      final painter = TextPainter(
        text: TextSpan(text: value, style: DefaultTextStyle.of(context).style.merge(style)),
        textDirection: Directionality.of(context),
        locale: Localizations.maybeLocaleOf(context),
        textScaler: text,
        maxLines: lines,
        ellipsis: '…',
      )..layout(maxWidth: textWidth);
      final height = painter.height;
      painter.dispose();
      return height;
    }
    var height = math.max(dense ? 96.0 : 112.0, figureSize + 15 + 2 * padding);
    for (final item in items) {
      final source = newsSourceLine(item);
      final content = measure(item.title, AppTextStyles.body.copyWith(fontSize: 17, fontWeight: FontWeight.w700), 3) +
          measure(petNewsCategoryLabel(context, item.species), AppTextStyles.caption, 1) +
          (source.isEmpty ? 0.0 : measure(source, AppTextStyles.bodySmall, 2));
      // Give each text its own measured height, not an equal flexible share.
      height = math.max(height, 2 * padding + content + 8);
    }
    return height;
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
    final items = widget.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxWidth;
            final card = math.min(HomeNewsCarousel.cardWidth, available * 0.92);
            final fraction = ((card + HomeNewsCarousel.gap) / available).clamp(0.05, 1.0);
            final actualCardWidth = available * fraction - HomeNewsCarousel.gap;
            return SizedBox(
              height: HomeNewsCarousel.heightOf(context, items, actualCardWidth, dense:widget.dense),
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
                  clipBehavior: Clip.hardEdge,
                  itemCount: items.length,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: HomeNewsCarousel.gap),
                    child: HomeNewsCard(item: items[i], onTap: () => widget.onOpen(items[i]), dense: widget.dense),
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
  const HomeNewsCard({super.key, required this.item, required this.onTap, this.dense = false});

  final PetNewsItem item;
  final VoidCallback onTap;
  final bool dense;

  /// Height of the coloured top.
  static const tintHeight = 84.0;

  @override
  Widget build(BuildContext context) {
    final source = newsSourceLine(item);
    return MergeSemantics(child:Semantics(link:true,child:Material(
      color:AppColors.primarySoft,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),
      clipBehavior:Clip.antiAlias,
      child:InkWell(onTap:onTap,child:Padding(padding:EdgeInsets.all(dense?8:14),child:Row(children:[
        Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(item.title,key:const ValueKey('home-news-title'),maxLines:3,overflow:TextOverflow.ellipsis,style:AppTextStyles.body.copyWith(fontSize:17,fontWeight:FontWeight.w700,color:AppColors.text)),
          Text(petNewsCategoryLabel(context,item.species),key:const ValueKey('home-news-category'),maxLines:1,overflow:TextOverflow.ellipsis,style:AppTextStyles.caption),
          if(source.isNotEmpty) Text(source,key:const ValueKey('home-news-source'),maxLines:2,overflow:TextOverflow.ellipsis,style:AppTextStyles.bodySmall),
        ])),
        const SizedBox(width:8),
        Column(mainAxisAlignment:MainAxisAlignment.center,children:[
          Container(key:const ValueKey('home-news-tint'),child:SpeciesFigure(species:item.species,size:dense?55:65,showBackground:false)),
          Icon(Icons.chevron_right_rounded,size:15,color:AppColors.primary),
        ]),
      ]))),
    )));
  }
}

/// One story: whose it is (figure), its title in full, where it comes from and
/// the sign that it opens the story. The rows of the news page.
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
                            Icons.chevron_right_rounded,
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
