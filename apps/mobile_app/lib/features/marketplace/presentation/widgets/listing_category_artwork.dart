import 'package:flutter/material.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../domain/marketplace_listing.dart';
import '../marketplace_labels.dart';

/// Category illustration, never a picture or claim about the item for sale.
/// Limited ads have withheld categories: the neutral symbol is intentional.
class ListingCategoryArtwork extends StatelessWidget {
  const ListingCategoryArtwork({super.key, required this.listing, this.size = 44});
  final MarketplaceListing listing;
  final double size;

  @override
  Widget build(BuildContext context) {
    final art = listing.isLimited ? null : switch (listing.category) {
      ListingCategory.feeding => CanvasArt.marketBowl,
      ListingCategory.toys => CanvasArt.ball,
      ListingCategory.leashesCollars => CanvasArt.walk,
      ListingCategory.hygieneGrooming => CanvasArt.brush,
      _ => null,
    };
    return ExcludeSemantics(child: art == null
        ? Icon(listing.isLimited ? Icons.sell_outlined : listingCategoryIcon(listing.category),
            size: size * .72, color: AppColors.primary)
        : CanvasArtwork(art, size: size));
  }
}
