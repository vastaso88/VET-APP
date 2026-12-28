import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_identity_colors.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_portrait_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_avatar.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('portrait saves only identity colour and cancels at 320px 2x dark=$dark',
        (tester) async {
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
      Color? saved;
      var completed = false;
      var photoRequested = false;
      await tester.pumpWidget(MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('it'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              saved = await Navigator.of(context).push<Color>(
                MaterialPageRoute(builder: (_) => PetPortraitPage(
                  species: 'Gatto', initialColor: petIdentityColors.first,
                  onChoosePhoto: () => photoRequested = true,
                )),
              );
              completed = true;
            },
            child: const Text('Open QA portrait'),
          ),
        )),
      ));
      await tester.tap(find.text('Open QA portrait'));
      await tester.pumpAndSettle();
      final preview = find.byType(PetRingAvatar);
      expect(tester.widget<PetRingAvatar>(preview).showRing, isFalse);
      expect(tester.widget<PetRingAvatar>(preview).size, 144);
      expect(tester.widget<PetRingAvatar>(preview).color, petIdentityColors.first);
      // The chips are lazily built below the first viewport at 2x.
      final amber = find.widgetWithText(ChoiceChip, 'Ambra');
      await tester.scrollUntilVisible(amber.hitTestable(), 100,
        scrollable: find.byType(Scrollable).first);
      // A lazy Wrap may be mounted before its selected chip reaches the viewport.
      await tester.ensureVisible(amber);
      await tester.pumpAndSettle();
      expect(amber.hitTestable(), findsOneWidget);
      await tester.tap(amber);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(amber).selected, isTrue);
      final save = find.byKey(const ValueKey('pet-portrait-use'));
      await tester.scrollUntilVisible(save.hitTestable(), 100,
        scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      expect(save.hitTestable(), findsOneWidget);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(completed, isTrue);
      expect(saved, petIdentityColors[1]);
      expect(tester.takeException(), isNull);
      completed = false;
      await tester.tap(find.text('Open QA portrait'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(PetPortraitPage))).pop();
      await tester.pumpAndSettle();
      expect(completed, isTrue);
      expect(saved, isNull);
      expect(photoRequested, isFalse);
      expect(tester.takeException(), isNull);
      completed = false;
      await tester.tap(find.text('Open QA portrait'));
      await tester.pumpAndSettle();
      final photo = find.byKey(const ValueKey('pet-portrait-choose-photo'));
      await tester.scrollUntilVisible(photo.hitTestable(), 100, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(photo);
      await tester.pumpAndSettle();
      await tester.tap(photo);
      await tester.pumpAndSettle();
      expect(completed, isTrue);
      expect(saved, isNull);
      expect(photoRequested, isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('it'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: PetPortraitPage(species: 'Pesce', initialColor: petIdentityColors.first),
      ));
      await tester.pumpAndSettle();
      final fishPreview = tester.widget<PetRingAvatar>(find.byType(PetRingAvatar));
      expect(fishPreview.showRing, isTrue);
      expect(fishPreview.color, petIdentityColors.first);
      expect(tester.takeException(), isNull);
    });
  }
}
