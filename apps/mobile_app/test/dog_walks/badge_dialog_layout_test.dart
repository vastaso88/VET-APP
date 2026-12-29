import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/canvas/canvas_artwork.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vet_app_mobile/features/dog_walks/domain/walk_session.dart';
import 'package:vet_app_mobile/shared/widgets/app_card.dart';
import 'package:vet_app_mobile/features/dog_walks/presentation/walk_labels.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/dog_walks/presentation/widgets/badge_earned_dialog.dart';
import 'package:vet_app_mobile/features/dog_walks/presentation/widgets/badge_gallery_dialog.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

void main() {
  setUpAll(() => initializeDateFormatting('it'));
  for (final palette in [AppPalette.light, AppPalette.dark]) {
    testWidgets('walk badges remain readable at narrow width and large text ($palette)', (tester) async {
      AppColors.use(palette);
      addTearDown(() => AppColors.use(AppPalette.light));
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2.4;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) => Scaffold(
          body: Column(children: [
            TextButton(
              onPressed: () => unawaited(showBadgeGalleryDialog(context, petId: 'nina', walksForPet: [])),
              child: const Text('gallery'),
            ),
            TextButton(
              onPressed: () => unawaited(showBadgeEarnedDialog(context, ['first_walk_pet_nina'])),
              child: const Text('earned'),
            ),
          ]),
        )),
      ));
      await tester.tap(find.text('gallery'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip(appL10n.commonBack));
      await tester.pumpAndSettle();
      await tester.tap(find.text('earned'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(CanvasArtwork), findsOneWidget);
      expect(find.text(appL10n.walksBadgeNameFirstWalk), findsOneWidget);
      expect(find.text(appL10n.walksBadgeDescFirstWalk), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip(appL10n.commonBack));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });
  }
  testWidgets('gallery features the most recent actual unlock for this pet', (tester) async {
    final first = DateTime(2026, 12, 21, 12);
    final second = DateTime(2026, 12, 22, 12);
    final walks = <WalkSession>[
      WalkSession(id:'first', ownerId:'owner', petId:'nina', status:WalkStatus.completed,
        startedAt:first, distanceMeters:500, durationSeconds:600),
      WalkSession(id:'second', ownerId:'owner', petId:'nina', status:WalkStatus.completed,
        startedAt:second, distanceMeters:600, durationSeconds:600),
      WalkSession(id:'other', ownerId:'owner', petId:'milo', status:WalkStatus.completed,
        startedAt:second.add(const Duration(days:1)), distanceMeters:50000, durationSeconds:4000),
    ];
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => unawaited(showBadgeGalleryDialog(context, petId:'nina', petName:'Nina', walksForPet:walks)),
          child: const Text('gallery'),
        ),
      )),
    ));
    await tester.tap(find.text('gallery'));
    await tester.pumpAndSettle();
    final hero = find.byType(AppCard);
    expect(hero, findsOneWidget);
    expect(find.descendant(of:hero, matching:find.text(appL10n.walksBadgeNameKm('1'))), findsOneWidget);
    expect(find.descendant(of:hero, matching:find.text('Nina · ${walkDateLabel(second)}')), findsOneWidget);
    expect(find.descendant(of:hero, matching:find.text(appL10n.walksBadgeNameKm('50'))), findsNothing);
    final firstTile = find.byKey(const ValueKey('walk-achievement-first_walk_pet_'));
    final kmTile = find.byKey(const ValueKey('walk-achievement-distance_1km_pet_'));
    final firstArt = find.descendant(of:firstTile, matching:find.byType(CanvasArtwork));
    final kmArt = find.descendant(of:kmTile, matching:find.byType(CanvasArtwork));
    expect(tester.widget<CanvasArtwork>(firstArt).art, CanvasArt.walk);
    expect(tester.widget<CanvasArtwork>(kmArt).art, CanvasArt.pin);
    expect(tester.takeException(), isNull);
  });
}
