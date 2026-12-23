import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/dog_walks/presentation/widgets/badge_earned_dialog.dart';
import 'package:vet_app_mobile/features/dog_walks/presentation/widgets/badge_gallery_dialog.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

void main() {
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
      expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip(appL10n.commonBack));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });
  }
}
