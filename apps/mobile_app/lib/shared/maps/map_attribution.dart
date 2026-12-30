import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../design_system/tokens/app_colors.dart';
import '../../l10n/l10n.dart';

/// The credit OpenStreetMap's tile usage policy asks for
/// (operations.osmfoundation.org/policies/tiles, read by the Orchestrator on 12/12/2026): the
/// exact words, always visible, bottom right, never behind a button. flutter_map's
/// RichAttributionWidget folds it into an «i» button, so no map of the app uses it any more.
const kOsmAttribution = '© OpenStreetMap contributors';

/// Room kept for the credit strip: controls placed in the bottom-right corner of a map sit at
/// least this far up, so they never cover it. One line is about 20 px; this leaves room for a
/// second line on a narrow screen or with a large system font.
const kMapAttributionHeight = 40.0;

final _copyrightPage = Uri.parse('https://www.openstreetmap.org/copyright');

/// Recommended by the same policy: where people can report a mistake in the map.
final _fixTheMapPage = Uri.parse('https://www.openstreetmap.org/fixthemap');

/// The map credit of every map of the app, in its bottom-right corner, on a semi-transparent
/// strip («in trasparenza, in basso a destra»: owner, 12/12/2026).
///
/// [compact] is for thumbnails inside a tappable card: the credit alone, not tappable, so a
/// tap still opens the card. [otherSources] are named after OpenStreetMap (e.g. «CARTO»).
class QuokkaMapAttribution extends StatelessWidget {
  const QuokkaMapAttribution({super.key, this.compact = false, this.otherSources = const []});

  final bool compact;
  final List<String> otherSources;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: compact ? 10 : 11, height: 1.2, color: AppColors.map.text);
    final credit = [kOsmAttribution, ...otherSources].join(' · ');
    final Widget content = compact
        ? Text(credit, style: style, maxLines: 1, overflow: TextOverflow.ellipsis)
        : Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Link(text: credit, uri: _copyrightPage, style: style),
              Text(' · ', style: style),
              _Link(text: context.l10n.mapReportError, uri: _fixTheMapPage, style: style),
            ],
          );
    return Align(
      alignment: Alignment.bottomRight,
      child: SafeArea(
        top: false,
        left: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 20),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.onMediaMuted,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(4)),
            ),
            child: Padding(
              // Clear of the round corner of the map's frame.
              padding: const EdgeInsets.fromLTRB(5, 3, 14, 4),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.text, required this.uri, required this.style});

  final String text;
  final Uri uri;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    // A plain gesture, not an InkWell: a map has no Material under its layers.
    return Semantics(
      link: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => launchUrl(uri, webOnlyWindowName: '_blank'),
          child: Text(text, style: style.copyWith(decoration: TextDecoration.underline)),
        ),
      ),
    );
  }
}
