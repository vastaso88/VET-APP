import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';

/// «Leggi il testo completo»: the full Terms and privacy policy live on the
/// site; the app only holds a short summary of each (the consent catalog).
///
/// One switch per page, both off: the privacy page goes online before the Terms, and a
/// button to a page that is not there would be an error. Build with
/// `--dart-define=LEGAL_PRIVACY_ONLINE=true` / `--dart-define=LEGAL_TERMS_ONLINE=true` once
/// each page is online. The address is configurable (`LEGAL_SITE_BASE`) and carries no
/// query, fragment or user data. Everything per page and per language is in this file.
const bool legalPrivacyOnline = bool.fromEnvironment('LEGAL_PRIVACY_ONLINE');
const bool legalTermsOnline = bool.fromEnvironment('LEGAL_TERMS_ONLINE');

/// Whether the site page of [consentKey] is online (false for a text with no site page).
bool legalSitePageOnline(String consentKey) => switch (consentKey) {
      'privacy_policy' => legalPrivacyOnline,
      'terms_of_service' => legalTermsOnline,
      _ => false,
    };

const String legalSiteBase = String.fromEnvironment('LEGAL_SITE_BASE',
    defaultValue: 'https://quokkapet.net');

/// consent key -> path segment on the site (to confirm with Normativa).
const Map<String, String> _legalPageSegments = {
  'terms_of_service': 'termini',
  'privacy_policy': 'privacy',
};

/// The site page of [consentKey] (see [legalSiteLanguage]), or null when that text
/// has no site page.
Uri? legalSitePage(String consentKey) {
  final segment = _legalPageSegments[consentKey];
  if (segment == null) return null;
  final base = legalSiteBase.endsWith('/')
      ? legalSiteBase.substring(0, legalSiteBase.length - 1)
      : legalSiteBase;
  return Uri.parse('$base/${legalSiteLanguage()}/$segment/');
}

/// «Avviso sull'intelligenza artificiale»: online since 29 December 2026, in Italian.
final Uri aiNoticeSitePage = Uri.parse('https://quokkapet.net/it/avviso-ia/');

/// The languages the site has pages in. Add one here once the site has it; any other app
/// language opens the Italian page (a missing folder would be a 404).
const Set<String> _siteLanguages = {'it'};

/// The language of the site pages: the app's own when the site has it, else Italian.
/// The one place the choice is made.
String legalSiteLanguage() {
  final app = AppLocaleHolder.current.languageCode;
  return _siteLanguages.contains(app) ? app : 'it';
}

/// Opens [page] in the external browser; false when no browser could take it.
Future<bool> openLegalSitePage(Uri page) async {
  try {
    return await launchUrl(page, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
