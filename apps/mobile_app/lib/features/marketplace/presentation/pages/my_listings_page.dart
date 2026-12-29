import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/auth/current_owner.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../data/marketplace_repository.dart';
import '../../data/marketplace_unread_store.dart';
import '../../domain/marketplace_listing.dart';
import '../marketplace_labels.dart';
import '../widgets/listing_removal_notice.dart';
import '../widgets/listing_category_artwork.dart';
import 'listing_detail_page.dart';
import '../widgets/marketplace_section_tabs.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../design_system/tokens/app_radii.dart';

/// The owner's own ads, whatever their state: the only place where an ad the team
/// took down is still to be found, with the reason. Open with or without a plan.
/// Pops `true` when something changed, so the Mercatino reloads.
class MyListingsPage extends StatefulWidget {
  const MyListingsPage({super.key, this.repository, this.currentOwnerId, this.onSectionSelected, this.showMap = false, this.onCreate});

  final MarketplaceRepository? repository;
  final String? currentOwnerId;
  final ValueChanged<MarketplaceSection>? onSectionSelected;
  final bool showMap;
  final Future<bool> Function()? onCreate;

  @override
  State<MyListingsPage> createState() => _MyListingsPageState();
}

class _MyListingsPageState extends State<MyListingsPage> {
  late final MarketplaceRepository _repository = widget.repository ?? MarketplaceRepository();
  List<MarketplaceListing>? _listings;
  bool _failed = false;

  /// The server answered without the ads: the connection is not the reason.
  bool _serverWithoutAds = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final listings = await _repository.loadMyListings(
        requesterId: widget.currentOwnerId ?? resolveCurrentOwnerId(),
      );
      if (!mounted) return;
      setState(() {
        _listings = listings;
        _failed = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _failed = _listings == null;
        _serverWithoutAds = error is ListingBackendUnavailableException && error.answered;
      });
    }
  }

  Future<void> _open(MarketplaceListing listing) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ListingDetailPage(
          listing: listing,
          repository: _repository,
          currentOwnerId: widget.currentOwnerId,
        ),
      ),
    );
    if (changed != true || !mounted) return;
    _changed = true;
    await _load();
  }

  Future<void> _create() async {
    final create = widget.onCreate;
    if (create == null) return;
    final changed = await create();
    if (changed && mounted) {
      _changed = true;
      await _load();
    }
  }

  Widget _createAction(BuildContext context) => SizedBox(width: double.infinity, child: FilledButton.icon(
    key: const ValueKey('marketplace-mine-create'),
    onPressed: _create,
    icon: const Icon(Icons.add_rounded),
    label: Text(context.l10n.marketplaceNewListing),
  ));

  Widget _messagesAction(BuildContext context) => AppCard(
    canvasStyle: CanvasCardStyle.row,
    padding: EdgeInsets.zero,
    child: ValueListenableBuilder<int>(
      valueListenable: MarketplaceUnreadStore.instance.count,
      builder: (context, unread, _) => ListTile(
        key: const ValueKey('marketplace-mine-messages'),
        onTap: () {
          widget.onSectionSelected!(MarketplaceSection.inbox);
          Navigator.of(context).pop(_changed);
        },
        leading: ExcludeSemantics(child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.secondarySoft,
            borderRadius: BorderRadius.circular(AppRadii.medium),
          ),
          child: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary),
        )),
        title: Text(context.l10n.marketplaceMessagesOpen(unread),
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
        trailing: Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: PageHeader(title: context.l10n.marketplaceMyListings),
        body: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (widget.onSectionSelected != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
              child: MarketplaceSectionTabs(selected: MarketplaceSection.mine, showMap: widget.showMap,
                onSelected: (section) {
                  widget.onSectionSelected!(section);
                  Navigator.of(context).pop(_changed);
                }),
            ),
          Expanded(child: _body(context)),
        ])),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final listings = _listings;
    if (listings == null && !_failed) return const Center(child: PetLoader());
    if (listings == null || listings.isEmpty) {
      return CenteredPageState(
        child: _failed
            ? EmptyState.icon(
                icon: Icons.cloud_off_outlined,
                text: _serverWithoutAds
                    ? context.l10n.marketplaceBackendUnavailable
                    : context.l10n.marketplaceLoadError,
                action: OutlinedButton(
                  onPressed: () {
                    setState(() => _failed = false);
                    unawaited(_load());
                  },
                  child: Text(context.l10n.commonRetry),
                ),
              )
            : EmptyState(text: context.l10n.marketplaceMyListingsEmpty,
              action: widget.onCreate == null ? null : _createAction(context)),
      );
    }
    final hasMessagesAction = widget.onSectionSelected != null;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.sm),
        itemCount: listings.length + (hasMessagesAction ? 1 : 0) + (widget.onCreate == null ? 0 : 1),
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index >= listings.length) {
            if (hasMessagesAction && index == listings.length) return _messagesAction(context);
            return _createAction(context);
          }
          final listing = listings[index];
          final hero = index == 0;
          final roomyHero = hero && MediaQuery.sizeOf(context).width >= 360 &&
              MediaQuery.textScalerOf(context).scale(14) <= 18;
          final subtitle = [
            listingStatusLabel(listing),
            listingPriceLabel(listing.priceCents, country: listing.country),
          ].join(' · ');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hero)
                AppCard(
                  key: ValueKey('my-listing-${listing.id}'),
                  canvasStyle: CanvasCardStyle.mint,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  onTap: () => _open(listing),
                  child: Row(children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(listing.title, style: (roomyHero ? AppTextStyles.title : AppTextStyles.body)
                            .copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: AppSpacing.xs),
                        Text(subtitle, style: AppTextStyles.bodySmall),
                      ],
                    )),
                    const SizedBox(width: AppSpacing.sm),
                    ListingCategoryArtwork(
                      key: const ValueKey('my-listing-category-hero'),
                      listing: listing, size: roomyHero ? 82 : 44,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    ExcludeSemantics(child: Icon(Icons.chevron_right_rounded, color: AppColors.mutedText)),
                  ]),
                )
              else
                AppCard(
                  canvasStyle: CanvasCardStyle.row,
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    key: ValueKey('my-listing-${listing.id}'),
                    onTap: () => _open(listing),
                    leading: ExcludeSemantics(child: Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(color: AppColors.secondarySoft,
                        borderRadius: BorderRadius.circular(AppRadii.medium)),
                      child: ListingCategoryArtwork(listing: listing, size: 38),
                    )),
                    title: Text(
                      listing.title,
                      style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
                    trailing: Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
                  ),
                ),
              if (listing.removal case final removal?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: ListingRemovalNotice(removal: removal),
                ),
            ],
          );
        },
      ),
    );
  }
}
