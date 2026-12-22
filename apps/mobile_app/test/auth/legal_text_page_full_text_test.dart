import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/auth/data/legal_site_pages.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/legal_text_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

Widget _page(
  String key, {
  bool online = false,
  bool shareable = false,
  Future<bool> Function(Uri)? open,
}) =>
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: LegalTextPage(
        consentKey: key,
        title: 'Termini',
        shareable: shareable,
        loadText: (_) async => 'Riassunto breve.',
        siteOnline: online,
        openSite: open ?? (_) async => true,
      ),
    );

Future<void> _load(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

void main() {
  const button = ValueKey('legal-read-full-text');

  testWidgets('off by default: no read-full-text button', (tester) async {
    expect(legalPrivacyOnline, isFalse);
    expect(legalTermsOnline, isFalse);
    expect(legalSitePageOnline('terms_of_service'), isFalse);
    expect(legalSitePageOnline('privacy_policy'), isFalse);
    await tester.pumpWidget(_page('terms_of_service'));
    await _load(tester);
    expect(find.byKey(button), findsNothing);
  });

  testWidgets('on: the button opens the site page of the text', (tester) async {
    final opened = <Uri>[];
    await tester
        .pumpWidget(_page('privacy_policy', online: true, open: (u) async {
      opened.add(u);
      return true;
    }));
    await _load(tester);
    expect(find.text('Leggi il testo completo'), findsOneWidget);
    await tester.ensureVisible(find.byKey(button));
    await tester.tap(find.byKey(button));
    await tester.pump();
    expect(opened.single.toString(), 'https://quokkapet.net/it/privacy/');
  });

  test('every app language opens the Italian page, the only one there is', () {
    expect(legalSitePage('terms_of_service').toString(),
        'https://quokkapet.net/it/termini/');
    expect(legalSiteLanguage(), 'it');
  });

  testWidgets('the preparing notice shows while off and is gone when on',
      (tester) async {
    await tester.pumpWidget(_page('privacy_policy', shareable: true));
    await _load(tester);
    expect(find.textContaining('in fase di completamento'), findsOneWidget);
    await tester
        .pumpWidget(_page('privacy_policy', shareable: true, online: true));
    await _load(tester);
    expect(find.textContaining('in fase di completamento'), findsNothing);
    expect(find.byKey(button), findsOneWidget);
  });

  testWidgets('no browser: a notice, no crash', (tester) async {
    await tester.pumpWidget(
        _page('terms_of_service', online: true, open: (_) async => false));
    await _load(tester);
    await tester.tap(find.byKey(button));
    await tester.pump();
    expect(find.text('Non riesco ad aprire la pagina. Riprova più tardi.'),
        findsOneWidget);
  });

  testWidgets('a text with no site page never shows it', (tester) async {
    await tester.pumpWidget(_page('marketing_email', online: true));
    await _load(tester);
    expect(find.byKey(button), findsNothing);
  });
}
