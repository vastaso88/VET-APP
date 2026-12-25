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
import '../../../pets/data/pet_demo_store.dart';
import '../../data/did_you_know_repository.dart';
import '../../data/pet_news_repository.dart';
import '../../domain/did_you_know.dart';
import '../../domain/for_all_animals.dart';
import '../../domain/pet_news_item.dart';
import '../widgets/did_you_know_card.dart';
import '../widgets/pet_news_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';

class NewsFeedPage extends StatefulWidget {
  const NewsFeedPage({super.key, this.repository, this.didYouKnow});

  /// Where the stories come from (tests); null: our server.
  final PetNewsRepository? repository;

  /// The «Lo sapevi?» cards (tests); null: those inside the app.
  final DidYouKnowRepository? didYouKnow;

  @override
  State<NewsFeedPage> createState() => _NewsFeedPageState();
}

class _NewsFeedPageState extends State<NewsFeedPage> {
  /// «Generale» first, right after «Tutti»: it is for every owner (owner, 24/12/2026).
  static final _categories = [
    petNewsGeneralCategory,
    ...allPetNewsCategories.where((category) => category != petNewsGeneralCategory),
  ];
  static const _cardsPerRefresh = 6;

  /// The «Lo sapevi?» cards shown at a time.
  static const _didYouKnowPerRefresh = 3;

  /// All the answer holds for a category: it is already on the phone.
  static const _poolPerCategory = 12;

  late final PetNewsRepository _repository = widget.repository ?? BackendPetNewsRepository();
  final _random = Random();

  bool _loading = true;
  bool _refreshing = false;
  List<PetNewsItem> _pool = [];
  List<PetNewsItem> _shown = [];

  /// The stories for every animal that follow the few of a species.
  List<PetNewsItem> _shownGeneral = const [];

  /// The «Lo sapevi?» cards between the two.
  List<DidYouKnowCard> _shownDidYouKnow = const [];
  DidYouKnowDeck? _deck;
  Set<String> _lastShownLinks = {};
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadPool();
  }

  /// Every category comes from the one answer the repository keeps: asked together, so a
  /// story filed under more than one category is known before the first card is drawn.
  Future<void> _loadPool() async {
    final results = await Future.wait([
      for (final category in _categories)
        _repository.fetchForSpecies(category, limit: _poolPerCategory),
    ]);
    _deck = await (widget.didYouKnow ?? DidYouKnowRepository()).deck();
    if (!mounted) return;
    _pool = [for (final items in results) ...items];
    _pickNext();
    setState(() => _loading = false);
  }

  void _pickNext() {
    final selected = _selectedCategory;
    final picked = pickNewsCards(
      candidates: selected == null
          ? _pool
          : _pool.where((item) => item.species == selected).toList(),
      count: _cardsPerRefresh,
      random: _random,
      avoidLinks: _lastShownLinks,
      requireGeneric: selected == null,
    );
    // Few stories on a species, or none: what is always true of it follows, then the stories
    // for every animal, under their own title.
    final didYouKnow = _nextDidYouKnow(picked.length);
    final links = {for (final item in picked) item.sourceUrl};
    final general = selected == null ||
            selected == petNewsGeneralCategory ||
            picked.length >= enoughNewsForASpecies
        ? const <PetNewsItem>[]
        : pickNewsCards(
            candidates: _pool
                .where((item) =>
                    item.species == petNewsGeneralCategory && !links.contains(item.sourceUrl))
                .toList(),
            count: _cardsPerRefresh - picked.length - didYouKnow.length,
            random: _random,
            avoidLinks: _lastShownLinks,
            requireGeneric: false,
          );

    setState(() {
      _shown = picked;
      _shownDidYouKnow = didYouKnow;
      _shownGeneral = general;
      _lastShownLinks = {
        for (final item in [...picked, ...general]) item.sourceUrl,
      };
    });
  }

  /// The «Lo sapevi?» cards of the chosen species when it has few stories; in «Tutti», those
  /// of the owner's animals when there is no story at all (no connection, or no news yet for
  /// the owner's country).
  List<DidYouKnowCard> _nextDidYouKnow(int stories) {
    final selected = _selectedCategory;
    final pets = PetDemoStore.instance.list();
    final owned = {for (final pet in pets) pet.species};
    final categories = switch (selected) {
      null => _pool.isNotEmpty ? const <String>{} : (owned.isEmpty ? _categories.toSet() : owned),
      petNewsGeneralCategory => const <String>{},
      _ => stories < enoughNewsForASpecies ? {selected} : const <String>{},
    };
    if (categories.isEmpty) return const [];
    return _deck?.next(categories: categories, pets: pets, count: _didYouKnowPerRefresh) ??
        const [];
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
    final cards = <Widget>[
      for (final item in _shown) PetNewsCard(item: item),
      for (final card in _shownDidYouKnow) DidYouKnowTile(key: ValueKey(card.id), card: card),
      if (_shownGeneral.isNotEmpty) ...[
        Semantics(
          header: true,
          child: Text(
            context.l10n.petNewsForAllAnimals,
            key: const ValueKey('news-general-title'),
            style: AppTextStyles.title,
          ),
        ),
        for (final item in _shownGeneral) PetNewsCard(item: item),
      ],
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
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
                      child: cards.isEmpty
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
                              itemCount: cards.length,
                              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                              itemBuilder: (_, index) => cards[index],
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
      // «Generale» stands out from the species: it is for every owner.
      color: selected
          ? AppColors.primary
          : isGenerale
              ? AppColors.primarySoft
              : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: selected || isGenerale ? AppColors.primary : AppColors.borderStrong,
            ),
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
  // and cats came twice in «Tutti», collaudo giro 13). One that is for every animal counts as
  // general, whichever of its copies the shuffle puts first.
  final links = <String>{};
  final general = {
    for (final item in candidates)
      if (item.species == petNewsGeneralCategory) item.sourceUrl,
  };
  // At random, the positive stories first (owner, 13/12/2026).
  final shuffled = positiveFirst(
    // a list first: positiveFirst reads it three times, and links.add must run once per story
    (List<PetNewsItem>.of(candidates)..shuffle(random))
        .where((item) =>
            (item.species == petNewsGeneralCategory || !general.contains(item.sourceUrl)) &&
            links.add(item.sourceUrl))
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
