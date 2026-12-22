import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/legal_text_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// «Termini di servizio: il testo non scorre e rimane a metà» (owner, build 50):
/// a long legal text reads to its very last line on a small and a large phone,
/// with the text enlarged by accessibility.
String _longText() => [
      for (var i = 1; i <= 80; i++)
        'Articolo $i. Questo è un paragrafo lungo del documento, che deve poter '
            'essere letto per intero scorrendo la pagina fino in fondo.',
      'ULTIMA RIGA DEL DOCUMENTO',
    ].join('\n\n');

void main() {
  const phones = {'320x568': Size(320, 568), '411x891': Size(411, 891)};
  for (final phone in phones.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('the last line is reachable, ${phone.key}, text x$scale', (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = phone.value;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('it'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: LegalTextPage(
            consentKey: 'terms_of_service',
            title: 'Termini di servizio',
            loadText: (_) async => _longText(),
          ),
        ));
        await tester.pump();
        await tester.pump();

        // One Text holds the whole document: scroll to the very end of the
        // page, then the bottom of that Text must be inside the screen.
        final position = tester.state<ScrollableState>(find.byType(Scrollable)).position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pump();

        final text = find.textContaining('ULTIMA RIGA DEL DOCUMENTO');
        expect(text, findsOneWidget);
        final box = tester.getRect(text);
        expect(box.bottom, lessThanOrEqualTo(phone.value.height));
        expect(box.bottom, greaterThan(0));
      });
    }
  }
}
