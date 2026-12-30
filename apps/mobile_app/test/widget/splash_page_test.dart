import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/router/app_router.dart';
import 'package:vet_app_mobile/app/splash/app_preloader.dart';
import 'package:vet_app_mobile/app/splash/splash_page.dart';
import 'package:vet_app_mobile/app/splash/splash_phrases.dart';
import 'package:vet_app_mobile/design_system/island/petrol_shore.dart';
import 'package:vet_app_mobile/design_system/island/quokka_face.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/shared/widgets/pet_loader.dart';
import 'package:vet_app_mobile/shared/widgets/quokka_logo.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../support/large_text.dart';

Widget _harness(SplashPage splash) {
  return MaterialApp(
    home: splash,
    onGenerateRoute: (settings) => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => Scaffold(body: Text('ROUTE:${settings.name}')),
    ),
  );
}

void main() {
  setUp(() => SplashPhrases.firstOf = (_) => 0);

  testWidgets('the phrases take turns, from any of them', (tester) async {
    final gate = Completer<void>();
    final all = splashPhrasesFor(appL10n);
    SplashPhrases.firstOf = (count) => count - 1;
    await tester.pumpWidget(
      _harness(
        SplashPage(
          restoreSignedIn: () async => true,
          preload: () => gate.future,
          resolveDestination: () async => AppRouter.homeShell,
          // Long enough to see them change (the real cap is shorter).
          maxWait: const Duration(seconds: 10),
        ),
      ),
    );
    for (final phrase in [all.last, all[0], all[1]]) {
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(phrase), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Text && all.contains(w.data)), findsOneWidget);
      await tester.pump(SplashPhrases.interval - const Duration(milliseconds: 500));
    }

    gate.complete();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  });

  testWidgets('every phrase, in every language, is whole on a small phone with large text',
      (tester) async {
    await loadRealFonts();
    AppColors.use(AppPalette.light,
        scene: ScenePalette.of(IslandScene.christmas, dark: false));
    addTearDown(() => AppColors.use(AppPalette.light));
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final locale in AppLocalizations.supportedLocales) {
      final phrases = splashPhrasesFor(lookupAppLocalizations(locale));
      for (final size in const [Size(320, 568), Size(360, 640), Size(360, 740), Size(411, 890)]) {
        tester.view.physicalSize = size;
        for (var i = 0; i < phrases.length; i++) {
          SplashPhrases.firstOf = (_) => i;
          await tester.pumpWidget(MaterialApp(
            key: UniqueKey(),
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: SplashPage(
              restoreSignedIn: () => Completer<bool>().future,
            ),
          ));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          final phrase = tester.getRect(find.text(phrases[i]));
          final shore = find.byType(PetrolShore);
          final foot =
              shore.evaluate().isEmpty ? size.height : tester.getRect(shore).top + 10;
          expect(phrase.bottom, lessThanOrEqualTo(foot), reason: '$locale $size ${phrases[i]}');
          for (final flake in find.byKey(const ValueKey('petrol-flake')).evaluate()) {
            final box = flake.renderObject! as RenderBox;
            expect((box.localToGlobal(Offset.zero) & box.size).inflate(2).overlaps(phrase),
                isFalse,
                reason: '$locale $size ${phrases[i]}');
          }
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('after a sign-in it stays while the app loads, and asks for access', (tester) async {
    final preload = Completer<void>();
    var asked = 0;
    await tester.pumpWidget(_harness(SplashPage.afterSignIn(
      preload: () => preload.future,
      resolveDestination: () async {
        asked++;
        return AppRouter.homeShell;
      },
    )));
    await tester.pump(splashMinAfterSignIn + const Duration(milliseconds: 500));
    expect(find.byType(PetLoader), findsOneWidget);
    preload.complete();
    await tester.pump();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsOneWidget);
    expect(asked, 1);
  });

  testWidgets('signed in: navigates only after the preload completes', (tester) async {
    final preload = Completer<void>();
    var preloadStarted = false;
    await tester.pumpWidget(
      _harness(
        SplashPage(
          restoreSignedIn: () async => true,
          preload: () {
            preloadStarted = true;
            return preload.future;
          },
          resolveDestination: () async => AppRouter.homeShell,
        ),
      ),
    );

    // Well past the minimum display time, but preload still pending.
    await tester.pump(splashMinDisplay + const Duration(seconds: 1));
    expect(preloadStarted, isTrue);
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsNothing);

    preload.complete();
    await tester.pump();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsOneWidget);
  });

  testWidgets('signed in: subscription gate result (paywall) is honored', (tester) async {
    await tester.pumpWidget(
      _harness(
        SplashPage(
          restoreSignedIn: () async => true,
          preload: () async {},
          resolveDestination: () async => AppRouter.paywall,
        ),
      ),
    );

    await tester.pump(splashMinDisplay);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('ROUTE:${AppRouter.paywall}'), findsOneWidget);
  });

  testWidgets('warm start: opens the saved tab after the minimum time, once the preload is in',
      (tester) async {
    var preloadCalls = 0;
    var gateCalls = 0;
    final harness = MaterialApp(
      home: SplashPage(
        restoreSignedIn: () async => true,
        warmTab: () async => 2,
        preload: () async => preloadCalls++,
        resolveDestination: () async {
          gateCalls++;
          return AppRouter.homeShell;
        },
      ),
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => Scaffold(body: Text('ROUTE:${settings.name}:${settings.arguments}')),
      ),
    );
    await tester.pumpWidget(harness);

    // Never before the minimum time, whatever the preload does.
    await tester.pump(splashMinDisplay - const Duration(milliseconds: 500));
    expect(find.text('ROUTE:${AppRouter.homeShell}:2'), findsNothing);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('ROUTE:${AppRouter.homeShell}:2'), findsOneWidget);
    expect(preloadCalls, 1);
    expect(gateCalls, 1);
  });

  testWidgets('warm start: the opening screen waits for the calendar and the news', (tester) async {
    final preload = Completer<void>();
    await tester.pumpWidget(
      _harness(
        SplashPage(
          restoreSignedIn: () async => true,
          warmTab: () async => 0,
          preload: () => preload.future,
          resolveDestination: () async => AppRouter.homeShell,
        ),
      ),
    );

    // Within the cap the logo waits for the preload...
    await tester.pump(splashMinDisplay + const Duration(milliseconds: 500));
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsNothing);

    preload.complete();
    await tester.pump();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsOneWidget);
  });

  testWidgets('slow network: the Home opens one second after the minimum time', (tester) async {
    final never = Completer<void>();
    await tester.pumpWidget(
      _harness(
        SplashPage(
          restoreSignedIn: () async => true,
          warmTab: () async => 0,
          preload: () => never.future,
          resolveDestination: () async => AppRouter.homeShell,
        ),
      ),
    );

    await tester.pump(splashMaxWait - const Duration(milliseconds: 200));
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsOneWidget);
    expect(splashMaxWait - splashMinDisplay, const Duration(seconds: 1));
    never.complete();
  });

  testWidgets('the animals and the reminders are waited for longer, up to a limit (owner, 30 Dec)',
      (tester) async {
    for (final slow in [const Duration(seconds: 6), const Duration(minutes: 1)]) {
      await tester.pumpWidget(_harness(SplashPage(
        key: UniqueKey(),
        restoreSignedIn: () async => true,
        warmTab: () async => 0,
        preload: () async {},
        essentials: () => Future<void>.delayed(slow),
        resolveDestination: () async => AppRouter.homeShell,
      )));
      await tester.pump(const Duration(milliseconds: 5900));
      expect(find.text('ROUTE:${AppRouter.homeShell}'), findsNothing);
      await tester.pump(slow < splashLongestWait ? const Duration(milliseconds: 200) : const Duration(milliseconds: 2200));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('ROUTE:${AppRouter.homeShell}'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('no network: after the cap the Home opens anyway', (tester) async {
    final never = Completer<void>();
    await tester.pumpWidget(
      _harness(
        SplashPage(
          restoreSignedIn: () async => true,
          warmTab: () async => 0,
          preload: () => never.future,
          resolveDestination: () async => AppRouter.homeShell,
          maxWait: const Duration(seconds: 6),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 5));
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsOneWidget);
    never.complete();
  });

  testWidgets('the opening screen shows the logo, the animal token and the phrases', (tester) async {
    final gate = Completer<void>();
    await tester.pumpWidget(
      _harness(
        SplashPage(
          restoreSignedIn: () async => true,
          preload: () => gate.future,
          resolveDestination: () async => AppRouter.homeShell,
        ),
      ),
    );

    // The head sits where the native splash draws it: centred, 112 dp high.
    final head = tester.getRect(find.byType(QuokkaFace));
    final screen = tester.getRect(find.byType(Scaffold).first);
    expect(head.height, closeTo(splashHeadSize, 0.01));
    expect(head.center.dx, closeTo(screen.center.dx, 0.5));
    expect(head.center.dy, closeTo(screen.center.dy, 0.5));
    // The name and the loader come under it.
    expect(find.byType(QuokkaWordmark), findsOneWidget);
    expect(tester.getRect(find.byType(QuokkaWordmark)).top, greaterThan(head.bottom));
    expect(tester.getRect(find.byType(PetLoader)).top,
        greaterThan(tester.getRect(find.byType(QuokkaWordmark)).bottom));
    expect(find.byType(PetLoader), findsOneWidget);
    expect(find.text('Capire è voler bene.'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, AppColors.brandDeep);

    gate.complete();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  });

  for (final scene in IslandScene.values) {
    testWidgets('the opening screen is dressed for the season as the first page: ${scene.name}',
        (tester) async {
      AppColors.use(AppPalette.light, scene: ScenePalette.of(scene, dark: false));
      addTearDown(() => AppColors.use(AppPalette.light));
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final size in const [Size(320, 480), Size(360, 640), Size(411, 890), Size(800, 360)]) {
        tester.view.physicalSize = size;
        final gate = Completer<void>();
        await tester.pumpWidget(_harness(SplashPage(
          key: ValueKey(size),
          restoreSignedIn: () async => true,
          preload: () => gate.future,
          resolveDestination: () async => AppRouter.homeShell,
        )));
        await tester.pump(const Duration(seconds: 1));

        expect(tester.widget<QuokkaFace>(find.byType(QuokkaFace)).hat, QuokkaHat.of(scene));
        expect(find.byType(PetrolFlakes),
            scene == IslandScene.christmas && size.height > 640 ? findsOneWidget : findsNothing);
        // The shore gives way on a low screen: it never reaches the words.
        final phrase = tester.getRect(find.text('Capire è voler bene.'));
        final shore = find.byType(PetrolShore);
        if (size.height >= 640) expect(shore, findsOneWidget, reason: '$size');
        if (shore.evaluate().isNotEmpty) {
          expect(phrase.bottom, lessThanOrEqualTo(tester.getRect(shore).top + 10),
              reason: '$size');
        }
        for (final flake in find.byKey(const ValueKey('petrol-flake')).evaluate()) {
          final box = flake.renderObject! as RenderBox;
          expect((box.localToGlobal(Offset.zero) & box.size).inflate(2).overlaps(phrase), isFalse,
              reason: '$size');
        }

        gate.complete();
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle(const Duration(milliseconds: 100));
        // Another app for the next size: this one has gone on to the Home.
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  test('Android has the same hats for the picture it shows before Flutter starts', () {
    const res = 'android/app/src/main/res';
    final themes = File('$res/values-v31/styles.xml').readAsStringSync();
    final head = RegExp('pathData="M510.*"')
        .firstMatch(File('$res/drawable/splash_icon.xml').readAsStringSync())!
        .group(0)!;
    for (final hat in QuokkaHat.values) {
      expect(themes, contains('@drawable/splash_icon_${hat.name}<'));
      expect(File('$res/drawable/splash_icon_${hat.name}.xml').readAsStringSync(), contains(head));
    }
  });

  testWidgets('warm start: a device revoked meanwhile lands on sign-in, not on the home',
      (tester) async {
    final gate = Completer<String>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: AppRouter.navigatorKey,
        home: SplashPage(
          restoreSignedIn: () async => true,
          warmTab: () async => 0,
          preload: () async {},
          resolveDestination: () => gate.future,
        ),
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => Scaffold(body: Text('ROUTE:${settings.name}')),
        ),
      ),
    );
    await tester.pump(splashMinDisplay + const Duration(milliseconds: 100));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsOneWidget);

    // The gate signed the owner out (device revoked) and answers "sign in".
    gate.complete(AppRouter.auth);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('ROUTE:${AppRouter.auth}'), findsOneWidget);
    expect(find.text('ROUTE:${AppRouter.homeShell}'), findsNothing);
  });

  testWidgets('signed out: skips preload, goes to login after min display', (tester) async {
    var preloadCalls = 0;
    await tester.pumpWidget(
      _harness(
        SplashPage(
          restoreSignedIn: () async => false,
          preload: () async => preloadCalls++,
          resolveDestination: () async => AppRouter.homeShell,
        ),
      ),
    );

    await tester.pump(splashMinDisplay - const Duration(milliseconds: 500));
    expect(find.text('ROUTE:${AppRouter.auth}'), findsNothing);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('ROUTE:${AppRouter.auth}'), findsOneWidget);
    expect(preloadCalls, 0);
  });

  test('AppPreloader runs tasks in parallel, tolerates failures and times out', () async {
    var started = 0;
    final slow = Completer<void>();
    final preloader = AppPreloader(
      timeout: const Duration(milliseconds: 100),
      tasks: [
        () async {
          started++;
          throw StateError('boom');
        },
        () {
          started++;
          return slow.future; // never completes within the timeout
        },
        () async => started++,
      ],
    );

    final stopwatch = Stopwatch()..start();
    await preloader.run();
    stopwatch.stop();

    expect(started, 3);
    expect(stopwatch.elapsedMilliseconds, lessThan(1000));
    slow.complete();
  });
}
