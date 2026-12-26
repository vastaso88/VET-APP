import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../shared/widgets/pet_loader.dart';
import '../../../../shared/widgets/pill_row.dart';


import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../pets/presentation/widgets/species_figure.dart';
import '../../../../shared/widgets/min_tap_target.dart';
import '../../data/pet_news_repository.dart';
import '../../domain/pet_news_item.dart';
import '../widgets/pet_news_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';

class NewsFeedPage extends StatefulWidget {
  const NewsFeedPage({super.key, this.repository, this.random});

  final PetNewsRepository? repository;
  final Random? random;

  @override
  State<NewsFeedPage> createState() => _NewsFeedPageState();
}

class _NewsFeedPageState extends State<NewsFeedPage> {
  static const _categories = allPetNewsCategories;
  static const _cardsPerRefresh = 6;

  late final _repository = widget.repository ?? BackendPetNewsRepository();
  late final _random = widget.random ?? Random();

  bool _loading = true;
  bool _refreshing = false;
  List<PetNewsItem> _pool = [];
  List<PetNewsItem> _shown = [];
  Set<String> _lastShownLinks = {};
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadPool();
  }

  // Reveals cards as soon as the FIRST batch of categories lands (see
  // fetchManyWithLimitStreaming — batches of 3, well under a second each in
  // practice) instead of blocking on every one of the 8 fixed categories,
  // which is what made this page feel slow even after speeding up the
  // batching itself. Later batches keep enriching `_pool` silently in the
  // background — visible on the next refresh or category switch, without
  // reshuffling cards the user is already looking at.
  Future<void> _loadPool() async {
    setState(() {
      _loading = true;
      _pool = [];
    });

    var revealed = false;
    await fetchManyWithLimitStreaming<List<PetNewsItem>>(
      _categories
          .map((c) => () => _repository.fetchForSpecies(c, limit: petNewsPoolLimitPerCategory))
          .toList(),
      onBatch: (batchResults) {
        if (!mounted) return;
        _pool = [..._pool, ...batchResults.expand((items) => items)];
        if (!revealed) {
          revealed = true;
          _pickNext();
          setState(() => _loading = false);
        } else {
          // The "Tutti" view landed its first batch before "Generale"'s —
          // once that batch shows up, splice a generic card into what's
          // already on screen instead of waiting for the next refresh (see
          // pickNewsCards' requireGeneric — this mirrors that guarantee for
          // a card set that's already shown).
          _insertLateGenericIfNeeded(batchResults.expand((items) => items));
        }
      },
    );
  }

  void _insertLateGenericIfNeeded(Iterable<PetNewsItem> newItems) {
    if (_selectedCategory != null) return;
    if (_shown.any((item) => item.species == 'Generale')) return;
    for (final item in newItems) {
      if (item.species == 'Generale') {
        setState(() {
          _shown = [..._shown.take(_cardsPerRefresh - 1), item];
          _lastShownLinks = _shown.map((i) => i.sourceUrl).toSet();
        });
        return;
      }
    }
  }

  void _pickNext() {
    final candidates = _selectedCategory == null
        ? _pool
        : _pool.where((item) => item.species == _selectedCategory).toList();

    final picked = pickNewsCards(
      candidates: candidates,
      count: _cardsPerRefresh,
      random: _random,
      avoidLinks: _lastShownLinks,
      requireGeneric: _selectedCategory == null,
    );

    setState(() {
      _shown = picked;
      _lastShownLinks = picked.map((item) => item.sourceUrl).toSet();
    });
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    _pickNext();
    setState(() => _refreshing = false);
  }

  void _selectCategory(String? category) {
    if (_selectedCategory == category) return;
    setState(() => _selectedCategory = category);
    _lastShownLinks = {};
    _pickNext();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(
        title: context.l10n.petNewsTitle,
        showBack: true,
        actions: [
          OutlineIconButton(
            tooltip: context.l10n.settingsLocationRefresh,
            onPressed: _refreshing ? null : _refresh,
            icon: Icons.refresh_rounded,
            child: _refreshing ? const PetLoader.small() : null,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _CategoryBar(
              categories: _categories,
              selected: _selectedCategory,
              onSelect: _selectCategory,
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: _loading
                  ? Center(child: PetLoader(label: context.l10n.petNewsLoading))
                  : RefreshIndicator(
                      onRefresh: _refresh,
                      child: _shown.isEmpty
                          ? ListView(
                              children: [
                                EmptyState(
                                  text: petNewsEditionServed()
                                      ? context.l10n.petNewsEmpty
                                      : context.l10n.petNewsEmptyLocal,
                                ),
                              ],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                0,
                                AppSpacing.lg,
                                AppSpacing.xxxl,
                              ),
                              itemCount: _shown.length,
                              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                              itemBuilder: (context, index) {
                                final card = PetNewsCard(
                                  item: _shown[index],
                                  featured: index == 0,
                                );
                                if (index != 1) return card;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(context.l10n.homeNewsMore,
                                        style: AppTextStyles.title),
                                    card,
                                  ],
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return PillRow(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      children: [
        _CategoryChip(
          label: context.l10n.petNewsCategoryAll,
          isAll: true,
          selected: selected == null,
          onTap: () => onSelect(null),
        ),
        for (final category in categories) ...[
          const SizedBox(width: AppSpacing.sm),
          _CategoryChip(
            label: petNewsCategoryLabel(context, category),
            species: category,
            selected: selected == category,
            onTap: () => onSelect(category),
          ),
        ],
      ],
    );
  }
}

/// Display name of a news category; [category] stays the technical value
/// (species key used by the repository and the picking logic).
String petNewsCategoryLabel(BuildContext context, String category) {
  final l10n = context.l10n;
  return switch (category) {
    'Cane' => l10n.petNewsCategoryDog,
    'Gatto' => l10n.petNewsCategoryCat,
    'Piccoli mammiferi' => l10n.petNewsCategorySmallMammals,
    'Uccello' => l10n.petNewsCategoryBird,
    'Rettili e anfibi' => l10n.petNewsCategoryReptiles,
    'Pesce' => l10n.petNewsCategoryFish,
    'Altro' => l10n.petNewsCategoryOther,
    'Generale' => l10n.petNewsCategoryGeneral,
    _ => category,
  };
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.species,
    this.isAll = false,
  });

  final String label;

  /// The technical category (also the species key); null for the "all" chip.
  final String? species;
  final bool isAll;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isGenerale = species == 'Generale';
    final isTutti = isAll;

    return MinTapTarget(
      onTap: onTap,
      child: Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: selected ? AppColors.primary : AppColors.borderStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isTutti)
                Icon(Icons.apps_rounded, size: 15, color: selected ? AppColors.onPrimary : AppColors.text)
              else if (isGenerale)
                Icon(Icons.campaign_outlined, size: 15, color: selected ? AppColors.onPrimary : AppColors.text)
              else
                SpeciesFigure.glyph(
                  species: species ?? label,
                  size: 20,
                  color: selected ? AppColors.onPrimary : AppColors.text,
                ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: selected ? AppColors.onPrimary : AppColors.text,
                  fontWeight: FontWeight.w700,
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

/// Picks [count] cards out of [candidates] for the shuffled feed, preferring
/// ones not in [avoidLinks] (so a refresh doesn't just re-show the same set)
/// — and, when [requireGeneric] is true, guaranteeing at least one
/// "Generale" card is included whenever [candidates] has one at all. Mirrors
/// Home's always-a-generic-story rule (selectHomeNewsSlots in
/// home_dashboard_page.dart) for this page's shuffled-6-cards layout instead
/// of fixed slots; [requireGeneric] should be false whenever the caller has
/// already filtered [candidates] to a single non-generic species, since
/// showing a "Generale" card there would fight the filter itself.
List<PetNewsItem> pickNewsCards({
  required List<PetNewsItem> candidates,
  required int count,
  required Random random,
  Set<String> avoidLinks = const {},
  bool requireGeneric = true,
}) {
  // One card per link: the pool holds a story once per category it belongs to (a story on dogs
  // and cats came twice in «Tutti», collaudo giro 13).
  final links = <String>{};
  // At random, the positive stories first (owner, 13/12/2026).
  final shuffled = positiveFirst(
    // a list first: positiveFirst reads it three times, and links.add must run once per story
    (List<PetNewsItem>.of(candidates)..shuffle(random))
        .where((item) => links.add(item.sourceUrl))
        .toList(),
  );
  final fresh = shuffled.where((item) => !avoidLinks.contains(item.sourceUrl)).toList();
  final source = fresh.length >= min(count, shuffled.length) ? fresh : shuffled;
  final picked = source.take(count).toList();

  if (requireGeneric && picked.isNotEmpty && !picked.any((item) => item.species == 'Generale')) {
    for (final item in shuffled) {
      if (item.species == 'Generale' && !picked.any((p) => p.sourceUrl == item.sourceUrl)) {
        picked[picked.length - 1] = item;
        break;
      }
    }
  }

  return picked;
}
