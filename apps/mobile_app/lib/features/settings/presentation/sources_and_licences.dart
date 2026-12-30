import 'package:url_launcher/url_launcher.dart';

/// Settings → Info → «Fonti e licenze» (docs/compliance/20 §4.3, §4.5): the
/// site page with the authors and licences of the documents behind the
/// chat's notes. Nothing about sources is shown in the chat (owner, 12/12/2026).
///
/// The entry stays hidden until the page is online at its final address:
/// build with `--dart-define=SOURCES_PAGE_ONLINE=true` once it is.
const bool sourcesPageOnline = bool.fromEnvironment('SOURCES_PAGE_ONLINE');

/// Opened directly (not the site's home), in the external browser, also from
/// the web build.
final Uri sourcesAndLicencesPage = Uri.parse('https://quokkapet.net/it/fonti-e-licenze/');

/// Opens the page; false when no browser could take it.
Future<bool> openSourcesAndLicences() async {
  try {
    return await launchUrl(sourcesAndLicencesPage, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
