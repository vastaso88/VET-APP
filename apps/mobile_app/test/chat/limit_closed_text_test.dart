import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

void main() {
  // Friday 18 December 2026, 06:00.
  final until = DateTime(2026, 12, 18, 6);

  Future<String> render(WidgetTester tester, Locale locale) async {
    late String text;
    AppLocaleHolder.current = locale;
    addTearDown(() => AppLocaleHolder.current = const Locale('it'));
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Builder(builder: (context) {
        text = limitClosedText(context, until);
        return const SizedBox();
      }),
    ));
    return text;
  }

  testWidgets('day uses the locale skeleton, time the app format', (tester) async {
    final de = await render(tester, const Locale('de'));
    expect(de, contains('Freitag, 18. Dezember'));
    expect(de, contains('um 6:00 Uhr'));
    final es = await render(tester, const Locale('es'));
    expect(es, contains('viernes, 18 de diciembre'));
    expect(es, contains('a las 6:00'));
    final en = await render(tester, const Locale('en'));
    expect(en, contains('Friday, December 18'));
    expect(en, contains('at 6:00 am'));
    final fr = await render(tester, const Locale('fr'));
    expect(fr, contains('vendredi 18 décembre'));
    expect(fr, contains('à 6 h'));
  });
}
