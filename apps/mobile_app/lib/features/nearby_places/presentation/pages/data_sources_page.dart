import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../local_events/presentation/pages/local_events_page.dart';
import '../../../settings/presentation/pages/sources_licences_page.dart';
import '../../data/radar_places_repository.dart';
import '../../domain/radar_data_source.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/app_card.dart';

/// "Fonti dati": where the radar's places come from and under which
/// license. The list of sources is fixed (attribution must be shown even
/// offline); the release and import date come from the backend when it
/// answers.
class DataSourcesPage extends StatefulWidget {
  const DataSourcesPage({super.key, this.repository, this.showLicencesLink = true});

  /// Injectable for tests; defaults to the real HTTP repository.
  final RadarPlacesRepository? repository;

  /// Avoid a duplicate return path when opened from the full licence index.
  final bool showLicencesLink;

  @override
  State<DataSourcesPage> createState() => _DataSourcesPageState();
}

class _DataSourcesPageState extends State<DataSourcesPage> {
  late final Future<RadarSourcesInfo> _sourcesFuture =
      (widget.repository ?? RadarPlacesRepository()).loadSources();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: context.l10n.placesSourcesTitle),
      body: SafeArea(
        child: FutureBuilder<RadarSourcesInfo>(
          future: _sourcesFuture,
          builder: (context, snapshot) {
            final info = snapshot.data ?? const RadarSourcesInfo();
            final imported = {for (final source in info.sources) source.source: source};
            final contact = info.supportContactEmail;
            return ListView(
              key: const ValueKey('radar-source-list'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              children: [
                Text(
                  context.l10n.placesSourcesIntro,
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                _NearbySourceLink(repository: widget.repository),
                const SizedBox(height: AppSpacing.md),
                for (final source in radarSourceCatalog.take(2))
                  _SourceCard(info: source, imported: imported[source.source]),
                const _ContributionCard(),
                if (widget.showLicencesLink)
                  ListTile(
                    key: const ValueKey('radar-source-licences'),
                    contentPadding: EdgeInsets.zero,
                    leading: const _SourceIcon(Icons.menu_book_outlined),
                    title: Text(context.l10n.settingsSourcesLicencesTitle, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => const SourcesLicencesPage(showMapSourcesLink: false),
                    )),
                  ),
                for (final source in radarSourceCatalog.skip(2))
                  _SourceCard(info: source, imported: imported[source.source]),
                const SizedBox(height: AppSpacing.md),
                if (snapshot.connectionState == ConnectionState.done)
                  Text(
                    contact == null
                        ? context.l10n.placesSourcesNoContact
                        : context.l10n.placesSourcesContact(contact),
                    style: AppTextStyles.bodySmall,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A real entry point into the same locality flow used by Activities.
/// Opening the catalogue itself does not request device location.
class _NearbySourceLink extends StatelessWidget {
  const _NearbySourceLink({this.repository});
  final RadarPlacesRepository? repository;

  @override
  Widget build(BuildContext context) => AppCard(
    key: const ValueKey('radar-source-nearby'),
    canvasStyle: CanvasCardStyle.mint,
    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => LocalEventsPage(radarPlacesRepository: repository),
    )),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.l10n.activitiesNearbyTitle, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
        Text(context.l10n.activitiesNearbySubtitle, style: AppTextStyles.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          Expanded(child: Text(context.l10n.canvasExploreMap,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700))),
          Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 18),
        ]),
      ])),
      const SizedBox(width: AppSpacing.sm),
      const ExcludeSemantics(child: CanvasArtwork(CanvasArt.pin, size: 56)),
    ]),
  );
}

class _SourceIcon extends StatelessWidget {
  const _SourceIcon(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: Container(
    width: 40, height: 40,
    decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(AppRadii.small)),
    child: Icon(icon, color: AppColors.primary, size: 22),
  ));
}

/// The concise index always shows attribution, licence and import date.
/// Expanding reveals the original description and official source link; no
/// attribution is removed or dependent on an online response.
class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.info, this.imported});

  final RadarSourceInfo info;
  final RadarDataSource? imported;

  @override
  Widget build(BuildContext context) {
    final imported = this.imported;
    return Column(children: [
      ExpansionTile(
        key: ValueKey('radar-source-${info.source}'),
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(left: 48, bottom: AppSpacing.sm),
        leading: _SourceIcon(
          info.source == 'openstreetmap_overpass' ? Icons.map_outlined :
              info.source == 'overture' ? Icons.public_rounded : Icons.location_city_rounded,
        ),
        title: Semantics(header: true, child: Text(info.name, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700))),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(info.attribution, style: AppTextStyles.caption),
          Text(context.l10n.placesSourceLicense(info.license), style: AppTextStyles.caption),
          if (imported != null)
            Text(
              context.l10n.placesSourceVersion(
                imported.release,
                formatAppDate(imported.importedAt.toLocal(), 'd MMMM yyyy'),
              ),
              style: AppTextStyles.caption,
            ),
        ]),
        shape: const Border(),
        collapsedShape: const Border(),
        children: [
          Align(alignment: Alignment.centerLeft, child: Text(info.description, style: AppTextStyles.bodySmall)),
          Align(alignment: Alignment.centerLeft, child: TextButton(
            key: ValueKey('radar-source-link-${info.source}'),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 48),
              alignment: AlignmentDirectional.centerStart,
            ),
            onPressed: () => launchUrl(Uri.parse(info.url), webOnlyWindowName: '_blank'),
            child: Text(context.l10n.placesSourceLicenseLink),
          )),
        ],
      ),
      Divider(height: 1, color: AppColors.border),
    ]);
  }
}

class _ContributionCard extends StatelessWidget {
  const _ContributionCard();
  @override
  Widget build(BuildContext context) => AppCard(
    key: const ValueKey('radar-user-source'),
    canvasStyle: CanvasCardStyle.row,
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _SourceIcon(Icons.person_outline_rounded),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text(radarUserSourceInfo.name, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700))),
        Text(radarUserSourceInfo.description, style: AppTextStyles.bodySmall),
        Text(radarUserSourceInfo.attribution, style: AppTextStyles.caption),
      ])),
    ]),
  );
}
