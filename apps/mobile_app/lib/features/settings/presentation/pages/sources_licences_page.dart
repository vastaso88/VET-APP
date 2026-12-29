import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../nearby_places/presentation/pages/data_sources_page.dart';
import '../../../nearby_places/domain/radar_data_source.dart';
import '../sources_and_licences.dart';

/// Offline font attribution and the real data-source catalogue. The canonical
/// website remains guarded by the existing build flag until it is published.
class SourcesLicencesPage extends StatelessWidget {
  const SourcesLicencesPage({super.key, this.onlineAvailable = sourcesPageOnline, this.showMapSourcesLink = true});

  final bool onlineAvailable;
  final bool showMapSourcesLink;

  // Copyright notices are reproduced as provided by the bundled OFL files;
  // proper names and licence names are not translated.
  static const _fonts = [
    ('Figtree', '© 2022 The Figtree Project Authors'),
    ('Fraunces', '© 2018 The Fraunces Project Authors'),
    ('Noto Color Emoji', '© 2022 Google Inc.'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final osm = radarSourceCatalog.firstWhere((source) => source.source == 'openstreetmap_overpass');
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: t.settingsSourcesLicencesTitle),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Semantics(header: true, child: Text(t.canvasTypography, style: AppTextStyles.heading)),
            for (final (name, attribution) in _fonts) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: _LicenceIcon(Icons.menu_book_outlined),
                title: Text(name, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(attribution, style: AppTextStyles.bodySmall),
                    Text(t.placesSourceLicense('SIL Open Font License 1.1'), style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              const Divider(),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('sources-licences-offline'),
              onPressed: () => showLicensePage(context: context, applicationName: 'Quokka'),
              icon: const Icon(Icons.description_outlined),
              label: Text(t.placesSourceLicenseLink),
            ),
            if (showMapSourcesLink) ...[
            const SizedBox(height: 24),
            Semantics(header: true, child: Text(t.placesMapShortTitle,
              key: const ValueKey('sources-licences-map-heading'),
              style: AppTextStyles.heading)),
            ListTile(
              key: const ValueKey('sources-licences-map'),
              contentPadding: EdgeInsets.zero,
              leading: _LicenceIcon(Icons.map_outlined),
              title: Text(t.settingsDataSourcesTitle),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.settingsDataSourcesSubtitle),
                  Text(osm.attribution, key: const ValueKey('sources-licences-osm-attribution'), style: AppTextStyles.caption),
                  Text(t.placesSourceLicense(osm.license), style: AppTextStyles.caption),
                ],
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const DataSourcesPage(showLicencesLink: false),
              )),
            ),
            const Divider(),
            ],
            if (onlineAvailable) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const ValueKey('sources-licences-website'),
                onPressed: () async {
                  if (!await openSourcesAndLicences() && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(sourcesAndLicencesPage.toString())),
                    );
                  }
                },
                icon: const Icon(Icons.open_in_new),
                label: Text(t.settingsSourcesLicencesSubtitle),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LicenceIcon extends StatelessWidget {
  const _LicenceIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.secondarySoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: AppColors.primary),
      );
}
