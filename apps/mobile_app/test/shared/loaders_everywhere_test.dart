import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/pages/news_feed_page.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/widgets/pet_loader.dart';

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the news page shows the spinning animal while it loads', (tester) async {
    await tester.pumpWidget(_app(const NewsFeedPage()));

    expect(find.byType(PetLoader), findsOneWidget);
    expect(find.text('Carico le notizie...'), findsOneWidget);

    await tester.pumpAndSettle(const Duration(milliseconds: 200));
  });

  testWidgets('the reminders page shows the spinning animal while it loads', (tester) async {
    await tester.pumpWidget(_app(const RemindersCalendarPage()));

    expect(find.byType(PetLoader), findsOneWidget);

    await tester.pumpAndSettle(const Duration(milliseconds: 200));
  });
}
