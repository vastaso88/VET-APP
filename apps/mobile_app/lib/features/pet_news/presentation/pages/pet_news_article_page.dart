import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../pets/presentation/widgets/species_figure.dart';
import '../../domain/pet_news_item.dart';

/// Displays only the headline and source supplied by our news feed.
/// PetNewsItem.extract currently contains the publisher's name, not article
/// text; no publisher page is fetched and no summary is fabricated.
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(title: t.petNewsTitle),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: AppColors.secondarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: ExcludeSemantics(
              child: Center(
                child: item.species == 'Generale'
                    ? const CanvasArtwork(CanvasArt.news, size: 96)
                    : SpeciesFigure(
                        species: item.species,
                        size: 96,
                        showBackground: false,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (original != null)
            Text(t.placesSourceLine(original.host), style: AppTextStyles.caption),
          if (source.isNotEmpty)
            SelectableText(source, style: AppTextStyles.caption),
          if (published != null)
            Text(formatAppDate(published, 'd MMM yyyy'), style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Text(item.title, style: AppTextStyles.display),
          const SizedBox(height: 24),
          if (original != null)
            FilledButton.icon(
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
      ),
    );
  }
}
