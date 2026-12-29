import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/auth/current_owner.dart';
import '../../../home/presentation/widgets/home_dashboard_primitives.dart';
import '../../data/listing_report_service.dart';
import '../../data/marketplace_messages_repository.dart';
import '../../data/marketplace_repository.dart';
import '../../domain/marketplace_conversation.dart';
import '../../domain/marketplace_listing.dart';
import '../marketplace_labels.dart';
import '../widgets/limited_marketplace_notice.dart';
import '../widgets/listing_photo.dart';
import '../widgets/listing_category_artwork.dart';
import '../widgets/listing_removal_notice.dart';
import 'create_listing_page.dart';
import 'marketplace_conversation_page.dart';
import 'marketplace_info_page.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/page_header.dart';

/// Pops `true` whenever the listing changed (edited, deleted, removed by
/// reports) so the list reloads.
class ListingDetailPage extends StatefulWidget {
  const ListingDetailPage({
    super.key,
    required this.listing,
    this.distanceMeters,
    this.repository,
    this.currentOwnerId,
    this.messagesRepository,
  });

  final MarketplaceListing listing;
  final double? distanceMeters;
  final MarketplaceRepository? repository;
  final String? currentOwnerId;
  final MarketplaceMessagesRepository? messagesRepository;

  @override
  State<ListingDetailPage> createState() => _ListingDetailPageState();
}

class _ListingDetailPageState extends State<ListingDetailPage> {
  late final MarketplaceRepository _repository = widget.repository ?? MarketplaceRepository();
  bool _busy = false;

  Map<String, String> _reasons(BuildContext context) => {
        'spam': context.l10n.marketplaceReasonSpam,
        'scam': context.l10n.marketplaceReasonScam,
        'prohibited_item': context.l10n.marketplaceReasonProhibitedItem,
        'inappropriate': context.l10n.marketplaceReasonInappropriate,
        'sells_animals': context.l10n.marketplaceReasonSellsAnimals,
        'other': context.l10n.marketplaceOther,
      };

  String get _currentOwnerId => widget.currentOwnerId ?? resolveCurrentOwnerId();

  // Whether "Scrivi al venditore" can be offered. Asked once; while it is on its
  // way, or when the backend cannot be asked, the button stays (a tap then
  // explains). A false answer shows a neutral sentence: it never says why.
  ListingMessagingStatus? _messaging;

  @override
  void initState() {
    super.initState();
    final listing = widget.listing;
    if (!listing.isLimited && !canManageListing(listing, _currentOwnerId)) {
      unawaited(_loadMessaging());
    }
  }

  Future<void> _loadMessaging() async {
    try {
      final status = await (widget.messagesRepository ?? MarketplaceMessagesRepository())
          .listingStatus(widget.listing.id);
      if (mounted) setState(() => _messaging = status);
    } on Exception {
      // Keep the button: the conversation page says what went wrong.
    }
  }

  bool get _canWriteToSeller {
    final status = _messaging;
    return status == null || status.conversation != null || status.canStart;
  }

  Future<void> _writeToSeller() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MarketplaceConversationPage(
          listingId: widget.listing.id,
          listingTitle: widget.listing.title,
          repository: widget.messagesRepository,
        ),
      ),
    );
  }

  Future<void> _reportListing() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.l10n.marketplaceReportListing),
        children: _reasons(context)
            .entries
            .map(
              (entry) => SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(entry.key),
                child: Text(entry.value),
              ),
            )
            .toList(),
      ),
    );
    if (reason == null) return;

    setState(() => _busy = true);
    final MarketplaceListing updated;
    try {
      updated = await ListingReportService(listingRepository: _repository).report(
        listing: widget.listing,
        reporterOwnerId: _currentOwnerId,
        reason: reason,
      );
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ListingRejectedException
                ? error.message
                : context.l10n.marketplaceMessagesActionFailed,
          ),
        ),
      );
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated.status == ListingStatus.removed
              ? context.l10n.marketplaceReportRemoved
              : context.l10n.marketplaceReportSent,
        ),
      ),
    );

    if (updated.status == ListingStatus.removed) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
    }
  }

  Future<void> _editListing() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CreateListingPage(
          existing: widget.listing,
          repository: _repository,
          currentOwnerId: widget.currentOwnerId,
        ),
      ),
    );
    if (saved != true || !mounted) return;
    // The edit page doesn't hand the result back; the list reloads it.
    Navigator.of(context).pop(true);
  }

  Future<void> _deleteListing() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.marketplaceDeleteConfirmTitle),
        content: Text(context.l10n.marketplaceDeleteConfirmBody(widget.listing.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _repository.deleteListing(widget.listing, requesterId: _currentOwnerId);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ListingPermissionException
                ? error.toString()
                : context.l10n.marketplaceDeleteFailed,
          ),
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.marketplaceDeleted)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final isOwner = canManageListing(listing, _currentOwnerId);
    final place = listingPlaceLabel(listing);
    final inlineDistance = place != null && widget.distanceMeters != null &&
        MediaQuery.sizeOf(context).width >= 360 &&
        MediaQuery.textScalerOf(context).scale(14) <= 19;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(title: context.l10n.canvasListingTitle),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.xxxl,
          ),
          children: [
            if (listing.removal case final removal?) ...[
              ListingRemovalNotice(removal: removal),
              const SizedBox(height: AppSpacing.xl),
            ],
            if (listing.photoUrls.isNotEmpty)
              _PhotoCarousel(urls: listing.photoUrls)
            else if (!listing.isLimited)
              // A category symbol, not a purported photo of the seller's item.
              LayoutBuilder(builder: (context, constraints) {
                final compact = constraints.maxWidth < 310 ||
                    MediaQuery.textScalerOf(context).scale(14) > 19;
                return AppCard(
                  canvasStyle: CanvasCardStyle.mint,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Center(
                    child: ListingCategoryArtwork(
                      key: const ValueKey('listing-category-hero'),
                      listing: listing,
                      size: compact ? 116 : 156,
                    ),
                  ),
                );
              }),
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(builder: (context, constraints) {
              final title = Semantics(header: true, child: Text(listing.title,
                key: const ValueKey('listing-title'), style: AppTextStyles.heading));
              final priceLabel = listingPriceLabel(listing.priceCents, country: listing.country);
              final stacked = constraints.maxWidth < 290 || MediaQuery.textScalerOf(context).scale(14) > 19;
              final price = Text(priceLabel, key: const ValueKey('listing-price'),
                textAlign: stacked ? TextAlign.start : TextAlign.end,
                style: AppTextStyles.title);
              if (stacked) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  title, const SizedBox(height: AppSpacing.xs), price,
                ]);
              }
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: title), const SizedBox(width: AppSpacing.md),
                // Preserve the localized price at the trailing edge without
                // allocating half the row to a short price.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.42),
                  child: price,
                ),
              ]);
            }),
            const SizedBox(height: AppSpacing.sm),
            if (place != null) ...[
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    listing.cityLabel == null ? place : context.l10n.marketplaceDetailApproxZone(place),
                    key: const ValueKey('listing-place'),
                    style: AppTextStyles.bodySmall,
                  ),
                  if (inlineDistance)
                    Text(
                      listingDistanceLabel(widget.distanceMeters),
                      key: const ValueKey('listing-distance-inline'),
                      style: AppTextStyles.bodySmall,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                if (!listing.isLimited) ...[
                  DashboardBadge(
                    label: listingCategoryLabel(listing.category),
                    tone: DashboardTone.info,
                  ),
                  DashboardBadge(
                    label: listingConditionLabel(listing.condition),
                    tone: DashboardTone.neutral,
                  ),
                ],
                if (widget.distanceMeters != null && !inlineDistance)
                  DashboardBadge(
                    key: const ValueKey('listing-distance-badge'),
                    label: listingDistanceLabel(widget.distanceMeters),
                    icon: Icons.location_on_outlined,
                    tone: DashboardTone.primary,
                  ),
              ],
            ),
            if (listing.species.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                context.l10n.marketplaceDetailForSpecies(
                  listing.species.map(listingSpeciesLabel).join(', '),
                ),
                style: AppTextStyles.bodySmall,
              ),
            ],
            if (listing.description != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(listing.description!, style: AppTextStyles.body),
            ],
            const SizedBox(height: AppSpacing.md),
            AppCard(
              canvasStyle: CanvasCardStyle.paper,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: Icon(Icons.person_outline_rounded, color: AppColors.primary)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(
                    context.l10n.marketplaceDetailPrivateSeller,
                    key: const ValueKey('listing-private-seller'),
                    style: AppTextStyles.bodySmall,
                  )),
                ],
              ),
            ),
            if (listing.isLimited) ...[
              const SizedBox(height: AppSpacing.xl),
              const LimitedMarketplaceNotice(),
            ],
            const SizedBox(height: AppSpacing.lg),
            // Without a plan the only action left is reporting (owner decision
            // 2026-11-08): the backend accepts it from everyone.
            if (listing.isLimited && !isOwner)
              DashboardActionButton(
                key: const ValueKey('marketplace-report-listing'),
                label: _busy
                    ? context.l10n.marketplaceReporting
                    : context.l10n.marketplaceReportListing,
                icon: Icons.flag_outlined,
                tone: DashboardTone.danger,
                filled: false,
                onPressed: _busy ? null : _reportListing,
              )
            else if (isOwner) ...[
              if (!listing.isLimited && listing.isEditable) ...[
                DashboardActionButton(
                  label: context.l10n.marketplaceEditListing,
                  icon: Icons.edit_outlined,
                  onPressed: _busy ? null : _editListing,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              DashboardActionButton(
                label: _busy
                    ? context.l10n.marketplaceDeleting
                    : context.l10n.marketplaceDeleteListing,
                icon: Icons.delete_outline_rounded,
                tone: DashboardTone.danger,
                filled: false,
                onPressed: _busy ? null : _deleteListing,
              ),
            ] else ...[
              if (_canWriteToSeller)
                DashboardActionButton(
                  key: const ValueKey('marketplace-write-to-seller'),
                  label: context.l10n.marketplaceMessagesWriteToSeller,
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: _busy ? null : _writeToSeller,
                )
              else
                Text(
                  context.l10n.marketplaceMessagesUnavailable,
                  key: const ValueKey('marketplace-write-unavailable'),
                  style: AppTextStyles.bodySmall,
                ),
              const SizedBox(height: AppSpacing.md),
              DashboardActionButton(
                label: _busy
                    ? context.l10n.marketplaceReporting
                    : context.l10n.marketplaceReportListing,
                icon: Icons.flag_outlined,
                tone: DashboardTone.danger,
                filled: false,
                onPressed: _busy ? null : _reportListing,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(builder: (_) => const MarketplaceInfoPage()),
              ),
              icon: const Icon(Icons.info_outline_rounded),
              label: Text(context.l10n.marketplaceInfoTitle),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoCarousel extends StatefulWidget {
  const _PhotoCarousel({required this.urls});

  final List<String> urls;

  @override
  State<_PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<_PhotoCarousel> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.large),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: PageView.builder(
              itemCount: widget.urls.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => ListingPhoto(url: widget.urls[index]),
            ),
          ),
        ),
        if (widget.urls.length > 1) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.urls.length,
              (index) => Container(
                width: index == _page ? 20 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  color: index == _page ? AppColors.primary : AppColors.borderStrong,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
