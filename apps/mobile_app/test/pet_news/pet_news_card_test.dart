import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/canvas/canvas_artwork.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/widgets/pet_news_card.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/pages/pet_news_article_page.dart';

void main() {
  testWidgets('a story opens the native summary and retains the original source',
      (tester) async {
    final handle = tester.ensureSemantics();
    const title = 'Esempio: il gatto anziano che cambia abitudini e come accompagnarlo in casa';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 358,
            child: PetNewsCard(
              item: PetNewsItem(
                species: 'Gatto',
                title: title,
                extract: 'Fonte di esempio',
                sourceUrl: 'https://example.com/',
                publishedAt: DateTime(2026, 11, 25),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(tester.widget<Text>(find.text(title)).maxLines, 3);
    expect(tester.getSemantics(find.text(title)), isSemantics(isLink: true));
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    expect(find.byType(PetNewsArticlePage), findsOneWidget);
    expect(find.descendant(of:find.byType(PetNewsArticlePage),
      matching:find.byWidgetPredicate((w) => w is CanvasArtwork && w.art == CanvasArt.ball)), findsOneWidget);
    final publisher = find.text('Fonte di esempio');
    final metadata = find.byKey(const ValueKey('news-article-metadata'));
    final date = find.byKey(const ValueKey('news-article-published'));
    final host = find.byKey(const ValueKey('news-article-source-host'));
    expect(publisher, findsOneWidget);
    expect(date, findsOneWidget);
    expect(host, findsOneWidget);
    expect(tester.widget<Text>(host).data, contains('example.com'));
    expect(tester.getRect(publisher).top, closeTo(tester.getRect(date).top, 4));
    expect(tester.getRect(host).top, greaterThan(tester.getRect(metadata).top));
    expect(find.byIcon(Icons.open_in_new), findsOneWidget);
    expect(find.byKey(const ValueKey('news-article-authorized-summary')), findsNothing,
      reason: 'The publisher label is not an article summary.');
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('only an explicitly authorized summary displays as selectable text', (tester) async {
    const summary = 'Riepilogo sintetico autorizzato per verificare la lettura interna.';
    await tester.pumpWidget(const MaterialApp(home: PetNewsArticlePage(item: PetNewsItem(
      species: 'Gatto',
      title: 'Titolo dimostrativo',
      extract: 'Fonte di esempio',
      sourceUrl: 'https://example.com/',
      authorizedSummary: summary,
    ))));
    await tester.pumpAndSettle();
    final summaryFinder = find.byKey(const ValueKey('news-article-authorized-summary'));
    expect(tester.widget<SelectableText>(summaryFinder).data, summary);
    expect(find.text('Fonte di esempio'), findsOneWidget);
    expect(tester.getRect(summaryFinder).top, greaterThan(tester.getRect(find.byKey(const ValueKey('news-article-title'))).bottom));
    expect(tester.getRect(find.byKey(const ValueKey('news-article-original'))).top,
      greaterThan(tester.getRect(summaryFinder).bottom));
    expect(tester.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    testWidgets('article remains scrollable at 320px and 2x text, dark=$dark',
        (tester) async {
      AppColors.use(dark ? AppPalette.dark : AppPalette.light);
      addTearDown(() => AppColors.use(AppPalette.light));
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const headline = 'Esempio: buongiorno agli animali e alle loro famiglie, '
          'una notizia dal titolo molto lungo';
      final item = PetNewsItem(
        species: 'Gatto',
        title: headline,
        extract: 'Fonte autorizzata',
        sourceUrl: 'javascript:alert(1)',
        authorizedSummary: 'Testo autorizzato dimostrativo, leggibile anche con caratteri ingranditi.',
        publishedAt: DateTime(2026, 12, 20),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: PetNewsArticlePage(item: item),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PetNewsArticlePage), findsOneWidget);
      expect(find.text('Fonte autorizzata'), findsOneWidget);
      final headlineFinder = find.text(headline);
      final articleScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ).first;
      if (headlineFinder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(headlineFinder, 120,
            scrollable: articleScrollable);
      }
      await tester.ensureVisible(headlineFinder);
      await tester.pumpAndSettle();
      expect(headlineFinder, findsOneWidget);
      // A read-only Text is not required to be a pointer hit target. Verify
      // its actual geometry in the scroll viewport and that it is not truncated.
      final headlineRect = tester.getRect(headlineFinder);
      final viewportRect = tester.getRect(find.byType(ListView));
      expect(headlineRect.overlaps(viewportRect), isTrue);
      expect(headlineRect.left, greaterThanOrEqualTo(viewportRect.left));
      expect(headlineRect.right, lessThanOrEqualTo(viewportRect.right));
      expect(tester.widget<Text>(headlineFinder).maxLines, isNull);
      final summary = find.byKey(const ValueKey('news-article-authorized-summary'));
      await tester.scrollUntilVisible(summary, 120, scrollable: articleScrollable);
      await tester.ensureVisible(summary);
      await tester.pumpAndSettle();
      final summaryRect = tester.getRect(summary);
      expect(summaryRect.overlaps(viewportRect), isTrue);
      expect(summaryRect.left, greaterThanOrEqualTo(viewportRect.left));
      expect(summaryRect.right, lessThanOrEqualTo(viewportRect.right));
      expect(tester.widget<SelectableText>(summary).maxLines, isNull);
      expect(tester.state<ScrollableState>(articleScrollable).position.maxScrollExtent,
          greaterThan(0));
      expect(find.byIcon(Icons.open_in_new), findsNothing,
          reason: 'unsafe URL must not be offered as a navigation action');
      expect(tester.takeException(), isNull);
    });
  }

}
