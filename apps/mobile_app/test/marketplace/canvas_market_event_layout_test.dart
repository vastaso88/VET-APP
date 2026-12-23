import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/local_activities/domain/local_activity.dart';
import 'package:vet_app_mobile/features/local_activities/presentation/pages/local_activity_detail_page.dart';
import 'package:vet_app_mobile/features/marketplace/data/marketplace_repository.dart';
import 'package:vet_app_mobile/features/marketplace/domain/marketplace_listing.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/marketplace_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

const center = Coordinates(latitude: 45.58, longitude: 9.27);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'vet_app.short_notice.marketplace': true}));
  for (final dark in [false, true]) {
    testWidgets('marketplace and event details remain scrollable at 320px with large text (dark=$dark)', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      AppColors.use(dark ? AppPalette.dark : AppPalette.light);
      addTearDown(() {
        AppColors.use(AppPalette.light);
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      Widget app(Widget child) => MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('it'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      );
      final listing = MarketplaceListing(
        id: 'qa-market', ownerId: 'seller', title: 'Ciotola doppia',
        category: ListingCategory.feeding, condition: ListingCondition.good,
        priceCents: 800, species: const [ListingSpecies.cat],
        location: center, country: 'IT', createdAt: DateTime(2026, 12, 21),
        updatedAt: DateTime(2026, 12, 21),
      );
      await tester.pumpWidget(app(MarketplacePage(
        repository: MarketplaceRepository.inMemory([listing]),
        referenceLoader: () async => center,
      )));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      // The local radius/preferences load uses platform channels; allow the real
      // microtask queue to complete just as the visual capture harness does.
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
      expect(find.byType(Scrollable), findsWidgets, reason: 'Marketplace data must load into a scrollable list');
      final target = find.text(listing.title);
      await tester.scrollUntilVisible(target, 180, scrollable: find.byType(Scrollable).first);
      expect(target, findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(app(LocalActivityDetailPage(
        activity: LocalActivity(
          id: 'qa-event', kind: LocalActivityKind.event,
          title: 'Una giornata al parco', location: center,
          startsAt: DateTime(2026, 12, 27, 10), endsAt: DateTime(2026, 12, 27, 16),
          addressLabel: 'Ingresso principale', description: 'Verifica grafica',
        ),
      )));
      await tester.pump();
      await tester.scrollUntilVisible(find.text('Ingresso principale'), 160,
        scrollable: find.byType(Scrollable).first);
      expect(find.text('Ingresso principale'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
