import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/canvas/canvas_artwork.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/events/data/events_repository.dart';
import 'package:vet_app_mobile/features/events/domain/event_entry.dart';
import 'package:vet_app_mobile/features/events/presentation/pages/events_page.dart';
import 'package:vet_app_mobile/l10n/date_formats.dart';
import 'package:vet_app_mobile/features/local_activities/domain/local_activity.dart';
import 'package:vet_app_mobile/features/local_activities/presentation/pages/local_activity_detail_page.dart';
import 'package:vet_app_mobile/features/marketplace/data/marketplace_repository.dart';
import 'package:vet_app_mobile/features/marketplace/data/listing_radius_store.dart';
import 'package:vet_app_mobile/features/marketplace/domain/marketplace_listing.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/marketplace_page.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/my_listings_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

const center = Coordinates(latitude: 45.58, longitude: 9.27);

class _Events extends EventsRepository {
  _Events(this.entries);
  final List<EventEntry> entries;
  @override
  Future<EventsLoadResult> loadEvents({
    required DateTime from, required DateTime to, String? country,
  }) async => EventsLoadResult(events: entries);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'vet_app.short_notice.marketplace': true});
    // Reset the singleton's cached loading future between light and dark tests.
    ListingRadiusStore.instance.resetForTest();
  });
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
      await tester.pumpAndSettle();
      expect(find.byType(Scrollable), findsWidgets, reason: 'Marketplace data must load into a scrollable list');
      final target = find.text(listing.title);
      await tester.scrollUntilVisible(target, 180, scrollable: find.byType(Scrollable).first);
      expect(target, findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(app(MyListingsPage(
        currentOwnerId: listing.ownerId,
        repository: MarketplaceRepository.inMemory([listing]),
      )));
      await tester.pumpAndSettle();
      final ownListing = find.byKey(ValueKey('my-listing-${listing.id}'));
      expect(ownListing.hitTestable(), findsOneWidget);
      expect(find.descendant(of: ownListing, matching: find.text(listing.title)),
          findsOneWidget);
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
      final firstDate = DateTime(2026, 12, 27);
      final nextDate = DateTime(2027, 1, 9);
      await tester.pumpWidget(app(EventsPage(
        now: () => DateTime(2026, 12, 24),
        repository: _Events([
          EventEntry(id: 'dec', title: 'Evento dicembre', eventType: 'pet_fair',
            level: EventLevel.local, startsOn: firstDate, endsOn: firstDate),
          EventEntry(id: 'jan', title: 'Evento gennaio', eventType: 'group_walk',
            level: EventLevel.local, startsOn: nextDate, endsOn: nextDate),
        ]),
      )));
      await tester.pumpAndSettle();
      final firstHeading = find.text(formatAppDate(firstDate, 'MMMM y'));
      await tester.scrollUntilVisible(firstHeading, 120,
        scrollable: find.byType(Scrollable).first);
      expect(firstHeading, findsOneWidget);
      final secondHeading = find.text(formatAppDate(nextDate, 'MMMM y'));
      await tester.scrollUntilVisible(secondHeading, 160,
        scrollable: find.byType(Scrollable).first);
      expect(secondHeading, findsOneWidget);
      final walkArt = find.byKey(const ValueKey('event-type-art-jan'));
      await tester.scrollUntilVisible(walkArt, 120, scrollable: find.byType(Scrollable).first);
      expect(tester.widget<CanvasArtwork>(walkArt).art, CanvasArt.walk);
      final suggest = find.byKey(const ValueKey('events-suggest-inline'));
      await tester.scrollUntilVisible(suggest, 120, scrollable: find.byType(Scrollable).first);
      expect(suggest.hitTestable(), findsOneWidget);
      final style = tester.widget<FilledButton>(suggest).style!;
      expect(style.backgroundColor!.resolve({}), AppColors.secondarySoft);
      expect(style.foregroundColor!.resolve({}), AppColors.text);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
