import '../marketplace_rules_acceptance.dart';
import '../../../../shared/widgets/short_notice.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/shell/home_shell_page.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../../shared/widgets/pill_row.dart';
import '../../../location/data/location_preference_store.dart';
import '../../../location/domain/coordinates.dart';
import '../../../location/presentation/reference_location.dart';
import '../../../billing/data/billing_demo_store.dart';
import '../../../settings/data/unit_settings_store.dart';
import '../../../territory/domain/territory.dart';
import '../../data/listing_radius_store.dart';
import '../../data/marketplace_messages_repository.dart';
import '../../data/marketplace_repository.dart';
import '../../domain/listing_filters.dart';
import '../../domain/marketplace_listing.dart';
import '../../domain/marketplace_restriction.dart';
import '../marketplace_labels.dart';
import '../widgets/limited_marketplace_notice.dart';
import '../widgets/marketplace_messages_button.dart';
import 'marketplace_info_page.dart';
import '../widgets/listing_photo.dart';
import '../widgets/listing_category_artwork.dart';
import 'create_listing_page.dart';
import 'listing_detail_page.dart';
import 'marketplace_map_page.dart';
import 'marketplace_conversations_page.dart';
import '../widgets/marketplace_section_tabs.dart';
import 'my_listings_page.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_field.dart';

/// The user's position for distances: the Località preference (its mode
/// decides between current position and residence), or null when neither
/// was ever set - then the Mercatino shows no ads at all (it is local: no
/// search without a centre) rather than measuring from an arbitrary city.
Future<Coordinates?> loadMarketplaceReferenceLocation() async {
  await LocationPreferenceStore.instance.ensureLoaded();
  final preference = LocationPreferenceStore.instance.preference;
  if (preference.current == null && preference.home == null) return null;
  return resolveReferenceLocation(preference, preference.current ?? preference.home!);
}

class MarketplacePage extends StatefulWidget {
  const MarketplacePage({
    super.key,
    this.repository,
    this.referenceLoader,
    this.messagesRepository,
  });

  /// Injectable for widget tests.
  final MarketplaceRepository? repository;
  final Future<Coordinates?> Function()? referenceLoader;
  final MarketplaceMessagesRepository? messagesRepository;

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  late final MarketplaceRepository _repository = widget.repository ?? MarketplaceRepository();
  // The radius the owner chose last time (kept on the phone), 50 km until
  // then; there is no "everywhere". Always km, whatever unit is shown.
  late ListingFilter _filter = ListingFilter(maxDistanceKm: ListingRadiusStore.instance.radiusKm);
  late Future<_MarketplaceViewData> _dataFuture;
  final _queryController = TextEditingController();

  // Set when the moderation team kept this owner out of the Mercatino: the page
  // says so and offers no new ad. Asked once; a failure leaves the page as it is.
  MarketplaceRestriction? _restriction;

  // Whether the last load found a position: null until it is read. Without
  // one the floating "Nuovo annuncio" would sit on "Imposta la posizione" (test
  // round 2), so the page offers it under that card instead.
  bool? _hasReference;

  Future<void> _loadRestriction() async {
    try {
      final restriction =
          await (widget.messagesRepository ?? MarketplaceMessagesRepository()).myRestriction();
      if (mounted) setState(() => _restriction = restriction);
    } on Exception {
      // Nothing to say: the backend refuses anyway.
    }
  }

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
    unawaited(_loadRestriction());
    // First opening on this phone: adults only, two private parties, privacy of
    // the conversations.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(showShortNoticeOnce(context, ShortNotice.marketplace));
    });
    // The owner may set the position in Impostazioni and come back.
    LocationPreferenceStore.instance.addListener(_onLocationChanged);
  }

  @override
  void dispose() {
    _queryController.dispose();
    LocationPreferenceStore.instance.removeListener(_onLocationChanged);
    super.dispose();
  }

  void _onLocationChanged() {
    if (!mounted) return;
    setState(() {
      _dataFuture = _loadData();
    });
  }

  Future<_MarketplaceViewData> _loadData() async {
    // The saved radius is read before the first search, so it is the one asked.
    await ListingRadiusStore.instance.ensureLoaded();
    _filter = _filter.withMaxDistance(ListingRadiusStore.instance.radiusKm);
    final reference = await (widget.referenceLoader ?? loadMarketplaceReferenceLocation)();
    if (mounted) setState(() => _hasReference = reference != null);
    // Without a position nothing is asked of the backend or the table.
    final listings = reference == null
        ? const <MarketplaceListing>[]
        : await _repository.loadNearbyListings(
            center: reference,
            radiusKm: clampMarketplaceRadiusKm(_filter.maxDistanceKm),
          );
    return _MarketplaceViewData(referenceLocation: reference, listings: listings);
  }

  Future<void> _reload() async {
    setState(() {
      _dataFuture = _loadData();
    });
    await _dataFuture;
  }

  /// A new radius asks again: the backend only returns what is inside it.
  void _selectRadius(double km) {
    unawaited(ListingRadiusStore.instance.save(km));
    setState(() {
      _filter = _filter.withMaxDistance(km);
      _dataFuture = _loadData();
    });
  }

  /// "Altro": any whole number of km (or miles, shown as such) from 1 to 300.
  Future<void> _askOtherRadius() async {
    final km = await showDialog<double>(
      context: context,
      builder: (_) => _OtherRadiusDialog(currentKm: _filter.maxDistanceKm),
    );
    if (km != null) _selectRadius(km);
  }

  Future<bool> _openCreateListing() async {
    // Publishing needs the accepted rules (browsing does not).
    if (!BillingDemoStore.instance.hasAccess || _restriction != null) return false;
    if (!await ensureMarketplaceRulesAccepted(context) || !mounted) return false;
    if (!BillingDemoStore.instance.hasAccess || _restriction != null) return false;
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => CreateListingPage(repository: _repository)),
    );
    if (created == true && mounted) await _reload();
    return created == true;
  }

  Future<void> _openListing(ListingMatch match) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ListingDetailPage(
          listing: match.listing,
          distanceMeters: match.distanceMeters,
          repository: _repository,
          messagesRepository: widget.messagesRepository,
        ),
      ),
    );
    if (changed == true) await _reload();
  }

  Future<void> _openSection(MarketplaceSection section) async {
    final navigator = Navigator.of(context);
    while (mounted && navigator.mounted && section != MarketplaceSection.listings) {
      final current = section;
      var next = MarketplaceSection.listings;
      void select(MarketplaceSection value) => next = value;
      bool? changed;
      final showMap = BillingDemoStore.instance.hasAccess;
      switch (current) {
        case MarketplaceSection.listings:
          return;
        case MarketplaceSection.map:
          if (!showMap) return;
          final _MarketplaceViewData data;
          try {
            data = await _dataFuture;
          } catch (_) {
            return; // the existing list displays the load error and retry
          }
          if (!mounted || !navigator.mounted) return;
          final reference = data.referenceLocation;
          changed = await navigator.push<bool>(MaterialPageRoute<bool>(
            builder: (_) => MarketplaceMapPage(
              matches: applyListingFilter(data.listings, _filter, reference: reference),
              reference: reference,
              radiusKm: reference == null ? null : _filter.maxDistanceKm,
              repository: _repository,
              onSectionSelected: select,
            ),
          ));
        case MarketplaceSection.mine:
          changed = await navigator.push<bool>(MaterialPageRoute<bool>(
            builder: (_) => MyListingsPage(
              repository: _repository, onSectionSelected: select, showMap: showMap,
              onCreate: showMap && _restriction == null ? _openCreateListing : null,
            ),
          ));
        case MarketplaceSection.inbox:
          await navigator.push<void>(MaterialPageRoute<void>(
            builder: (_) => MarketplaceConversationsPage(
              repository: widget.messagesRepository, onSectionSelected: select, showMap: showMap,
            ),
          ));
      }
      if (!mounted) return;
      if (changed == true) {
        try {
          await _reload();
        } catch (_) {
          return; // list retains the normal retry path
        }
      }
      section = next;
    }
  }

  @override
  Widget build(BuildContext context) {
    // An owner without a plan browses the first look of each ad and cannot
    // act (the backend refuses anyway): no map, no new ad, no filters that
    // need the details it withholds.
    final limited = !BillingDemoStore.instance.hasAccess;
    final canCreate = !limited && _restriction == null;
    final viewport = MediaQuery.sizeOf(context);
    final fullWidthCreate = viewport.width >= 360 && viewport.width <= 500 &&
        viewport.height >= 650 && MediaQuery.textScalerOf(context).scale(14) <= 18 &&
        MediaQuery.viewInsetsOf(context).bottom == 0;
    final showCreate = canCreate && _hasReference != false;
    final dockCreate = showCreate && fullWidthCreate;
    Widget createAction() => FloatingActionButton.extended(
      key: const ValueKey('marketplace-create-floating'),
      onPressed: _openCreateListing,
      icon: const Icon(Icons.add),
      label: Text(context.l10n.marketplaceNewListing),
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(
        title: context.l10n.canvasMarket,
        actions: [
          const MarketplaceInfoButton(returnToListings: true),
          MarketplaceMessagesButton(repository: widget.messagesRepository,
            onOpen: () => _openSection(MarketplaceSection.inbox)),
        ],
      ),
      // Keep the standard full-width action outside the scroll viewport:
      // listing cards and their metadata must not sit underneath it.
      bottomNavigationBar: dockCreate
          ? SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md,
              ),
              child: createAction(),
            )
          : null,
      floatingActionButton: showCreate && !dockCreate ? createAction() : null,
      body: SafeArea(
        child: FutureBuilder<_MarketplaceViewData>(
          future: _dataFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return CenteredPageState(
                child: EmptyState.icon(
                  icon: Icons.cloud_off_outlined,
                  text: context.l10n.marketplaceLoadError,
                  action: OutlinedButton(
                    onPressed: _reload,
                    child: Text(context.l10n.commonRetry),
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: PetLoader());
            }

            final data = snapshot.data!;
            final matches = applyListingFilter(
              data.listings,
              _filter,
              reference: data.referenceLocation,
            );

            final pinTabs = MediaQuery.viewInsetsOf(context).bottom == 0;
            // Keep the genuine legal copy and all three filter controls.
            // In the normal two-column viewport, tighten only their gaps
            // and card insets; touch targets, text and compact fallback stay.
            final compactGrid = fullWidthCreate && viewport.width >= 360 &&
                MediaQuery.textScalerOf(context).scale(14) <= 16;
            final filterGap = compactGrid ? AppSpacing.xs : AppSpacing.sm;
            final tabs = MarketplaceSectionTabs(selected: MarketplaceSection.listings,
              onSelected: _openSection, showMap: !limited);
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (pinTabs) Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                child: tabs,
              ),
              Expanded(child: RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  0,
                  AppSpacing.page,
                  dockCreate ? AppSpacing.md : AppSpacing.xxxxl + AppSpacing.xl,
                ),
                children: [
                  if (!pinTabs) ...[tabs, const SizedBox(height: AppSpacing.sm)],
                  Text(
                    context.l10n.marketplaceIntro,
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.marketplaceRules,
                    key: const ValueKey('marketplace-rules'),
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (_restriction case final restriction?) ...[
                    _RestrictionNotice(text: restriction.message(context.l10n)),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (limited) ...[
                    const LimitedMarketplaceNotice(),
                    const SizedBox(height: AppSpacing.lg),
                  ] else ...[
                    if (data.referenceLocation != null) ...[
                      AppField(
                        label: context.l10n.marketplaceSearchNearby,
                        child: TextField(
                        key: const ValueKey('marketplace-search'),
                        controller: _queryController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _filter.query.isEmpty ? null : IconButton(
                            tooltip: context.l10n.marketplaceSearchClear,
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _queryController.clear();
                              setState(() => _filter = _filter.withQuery(''));
                            },
                          ),
                        ),
                        onChanged: (query) => setState(() => _filter = _filter.withQuery(query)),
                        ),
                      ),
                      SizedBox(height: filterGap),
                    ],
                    _CategoryFilterRow(
                      selected: _filter.category,
                      onSelected: (category) =>
                          setState(() => _filter = _filter.withCategory(category)),
                    ),
                    SizedBox(height: filterGap),
                    _SpeciesFilterRow(
                      selected: _filter.species,
                      onSelected: (species) =>
                          setState(() => _filter = _filter.withSpecies(species)),
                    ),
                    SizedBox(height: filterGap),
                  ],
                  // Without a position there is nothing to measure from.
                  if (data.referenceLocation != null)
                    _DistanceFilterRow(
                      selected: _filter.maxDistanceKm,
                      onSelected: _selectRadius,
                      onOther: _askOtherRadius,
                    ),
                  SizedBox(height: compactGrid ? AppSpacing.sm : AppSpacing.lg),
                  if (data.referenceLocation == null) ...[
                    EmptyState(
                      padding: EdgeInsets.zero,
                      text: context.l10n.marketplaceNeedsLocation,
                      action: FilledButton.icon(
                        key: const ValueKey('marketplace-set-location'),
                        onPressed: HomeShellNavigation.showSettingsLocation,
                        icon: const Icon(Icons.place_outlined),
                        label: Text(context.l10n.marketplaceSetLocationAction),
                      ),
                    ),
                    // In the page, not floating: nothing covers the card's button.
                    if (canCreate) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Center(
                        child: OutlinedButton.icon(
                          key: const ValueKey('marketplace-new-listing-inline'),
                          onPressed: _openCreateListing,
                          icon: const Icon(Icons.add),
                          label: Text(context.l10n.marketplaceNewListing),
                        ),
                      ),
                    ],
                  ] else if (matches.isEmpty)
                    EmptyState(
                      padding: EdgeInsets.zero,
                      text: context.l10n.marketplaceEmptyFiltered,
                    )
                  else
                    LayoutBuilder(builder: (context, constraints) {
                      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                      final columns = constraints.maxWidth >= 320 && scale <= 1.35 ? 2 : 1;
                      final compactCards = compactGrid && columns == 2;
                      final gap = compactCards ? AppSpacing.sm : AppSpacing.md;
                      final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (var index = 0; index < matches.length; index++)
                            SizedBox(
                              width: width,
                              child: _ListingRow(
                                match: matches[index],
                                onTap: () => _openListing(matches[index]),
                                mint: index.isOdd,
                                compact: compactCards,
                              ),
                            ),
                        ],
                      );
                    }),
                ],
              ),
            )),
            ]);
          },
        ),
      ),
    );
  }
}

class _MarketplaceViewData {
  const _MarketplaceViewData({required this.referenceLocation, required this.listings});

  final Coordinates? referenceLocation;
  final List<MarketplaceListing> listings;
}

class _ListingRow extends StatelessWidget {
  const _ListingRow({
    required this.match, required this.onTap, required this.mint, required this.compact,
  });

  final ListingMatch match;
  final VoidCallback onTap;
  final bool mint;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final listing = match.listing;
    final priceAndDistance = [
      listingPriceLabel(listing.priceCents, country: listing.country),
      listingDistanceLabel(match.distanceMeters),
    ].join(' · ');
    final details = [
      if (!listing.isLimited) listingConditionLabel(listing.condition),
      if (listingPlaceLabel(listing) case final place?) place,
    ];
    final artExtent = compact
        ? (listing.photoUrls.isNotEmpty ? 44.0 : 38.0)
        : (listing.photoUrls.isNotEmpty ? 52.0 : 44.0);
    return AppCard(
      key: ValueKey('marketplace-card-${listing.id}'),
      canvasStyle: mint ? CanvasCardStyle.mint : CanvasCardStyle.standard,
      padding: EdgeInsets.all(compact ? AppSpacing.sm : AppSpacing.md),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.medium),
                child: SizedBox(
                  width: artExtent,
                  height: artExtent,
                  child: listing.photoUrls.isNotEmpty
                      ? ListingPhoto(url: listing.photoUrls.first)
                      : ListingCategoryArtwork(listing: listing, size: artExtent),
                ),
              ),
              const Spacer(),
              Icon(Icons.arrow_outward_rounded, color: AppColors.primary, size: 18),
            ],
          ),
          SizedBox(height: compact ? AppSpacing.xs : AppSpacing.sm),
          Text(listing.title, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            priceAndDistance,
            key: ValueKey('marketplace-card-price-${listing.id}'),
            style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
          ),
          if (details.isNotEmpty)
            Text(
              details.join(' · '),
              key: ValueKey('marketplace-card-meta-${listing.id}'),
              style: AppTextStyles.caption,
            ),
        ],
      ),
    );
  }
}

class _CategoryFilterRow extends StatelessWidget {
  const _CategoryFilterRow({required this.selected, required this.onSelected});

  final ListingCategory? selected;
  final ValueChanged<ListingCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return PillRow(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: ChoiceChip(
            materialTapTargetSize: MaterialTapTargetSize.padded,
            label: Text(context.l10n.marketplaceFilterAllCategories),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
        ),
        ...ListingCategory.values.map(
          (category) => Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: ChoiceChip(
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Text(listingCategoryLabel(category)),
              selected: selected == category,
              onSelected: (_) => onSelected(category),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Tutti gli animali" plus each concrete species. Picking one also keeps
/// the listings meant for all species (ListingSpecies.allSpecies).
class _SpeciesFilterRow extends StatelessWidget {
  const _SpeciesFilterRow({required this.selected, required this.onSelected});

  final ListingSpecies? selected;
  final ValueChanged<ListingSpecies?> onSelected;

  @override
  Widget build(BuildContext context) {
    return PillRow(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: ChoiceChip(
            materialTapTargetSize: MaterialTapTargetSize.padded,
            label: Text(context.l10n.marketplaceFilterAllSpecies),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
        ),
        ...ListingSpecies.values.where((species) => species != ListingSpecies.allSpecies).map(
              (species) => Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  label: Text(listingSpeciesLabel(species)),
                  selected: selected == species,
                  onSelected: (_) => onSelected(species),
                ),
              ),
            ),
      ],
    );
  }
}

class _DistanceFilterRow extends StatelessWidget {
  const _DistanceFilterRow({
    required this.selected,
    required this.onSelected,
    required this.onOther,
  });

  final double selected;
  final ValueChanged<double> onSelected;
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    return PillRow(
      children: [
        Padding(
          padding: EdgeInsets.only(right: AppSpacing.sm),
          child: Icon(Icons.near_me_outlined, size: 18, color: AppColors.secondaryText),
        ),
        ...marketplaceRadiusOptionsKm.map(
          (km) => Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: ChoiceChip(
              materialTapTargetSize: MaterialTapTargetSize.padded,
              key: ValueKey('marketplace-radius-${km.round()}'),
              label: Text(listingDistanceFilterLabel(km)),
              selected: selected == km,
              onSelected: (_) => onSelected(km),
            ),
          ),
        ),
        // "Altro" is selected whenever the radius is not one of the quick
        // choices, and then shows the value.
        ChoiceChip(
          materialTapTargetSize: MaterialTapTargetSize.padded,
          key: const ValueKey('marketplace-radius-other'),
          label: Text(
            marketplaceRadiusOptionsKm.contains(selected)
                ? context.l10n.marketplaceDistanceOther
                : context.l10n.marketplaceDistanceOtherValue(
                    listingDistanceFilterLabel(selected),
                  ),
          ),
          selected: !marketplaceRadiusOptionsKm.contains(selected),
          onSelected: (_) => onOther(),
        ),
      ],
    );
  }
}

/// The "Altro" field: one whole number in the unit the owner reads, checked
/// against 1-300 km before it is accepted; what comes out is always km.
class _OtherRadiusDialog extends StatefulWidget {
  const _OtherRadiusDialog({required this.currentKm});

  final double currentKm;

  @override
  State<_OtherRadiusDialog> createState() => _OtherRadiusDialogState();
}

class _OtherRadiusDialogState extends State<_OtherRadiusDialog> {
  late final bool _miles = UnitSettingsStore.instance.system.usesMiles;
  late final TextEditingController _controller = TextEditingController(
    text: marketplaceRadiusOptionsKm.contains(widget.currentKm)
        ? ''
        : (_miles ? kmToMiles(widget.currentKm).round() : widget.currentKm.round()).toString(),
  );
  bool _invalid = false;

  String get _unit => _miles ? 'mi' : 'km';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final km = marketplaceRadiusFromInput(_controller.text, miles: _miles);
    if (km == null) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(km);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final min = marketplaceMinRadiusKm.toInt();
    final max = marketplaceMaxRadiusInput(miles: _miles);
    return AlertDialog(
      title: Text(l10n.marketplaceDistanceDialogTitle),
      content: TextField(
        key: const ValueKey('marketplace-radius-field'),
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          helperText: l10n.marketplaceDistanceDialogHelp(min, max, _unit),
          helperMaxLines: 2,
          errorText: _invalid ? l10n.marketplaceDistanceDialogInvalid(min, max, _unit) : null,
          errorMaxLines: 3,
          suffixText: _unit,
        ),
        onChanged: (_) {
          if (_invalid) setState(() => _invalid = false);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('marketplace-radius-confirm'),
          onPressed: _submit,
          child: Text(l10n.commonConfirm),
        ),
      ],
    );
  }
}

/// Said to an owner the moderation team kept out of the Mercatino.
class _RestrictionNotice extends StatelessWidget {
  const _RestrictionNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('marketplace-restricted-notice'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.block_rounded, color: AppColors.dangerStrong, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.dangerStrong),
            ),
          ),
        ],
      ),
    );
  }
}
