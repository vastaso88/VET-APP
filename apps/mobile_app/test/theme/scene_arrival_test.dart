import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/phone_palette.dart';
import 'package:vet_app_mobile/design_system/island/island_landscape.dart';
import 'package:vet_app_mobile/design_system/island/scene_arrival.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/settings/data/festive_backgrounds_store.dart';

class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) =>
      Text(AppColors.scene.scene.name, textDirection: TextDirection.ltr);
}

class _Island extends StatelessWidget {
  const _Island();

  @override
  Widget build(BuildContext context) => const Column(
        textDirection: TextDirection.ltr,
        children: [IslandLandscape(height: 260, horizon: 200), _Probe()],
      );
}

/// A new season arrives once, the first time the app is opened in it.
void main() {
  final store = FestiveBackgroundsStore.instance;
  final arrival = SceneArrival.instance;
  final fading = find.byWidgetPredicate((widget) => widget is RawImage && widget.image != null);

  // 7 January: the day after Christmas comes down.
  Widget app({Widget page = const _Island()}) =>
      PhonePalette(clock: () => DateTime(2027, 1, 7, 9), builder: (_) => page);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await store.clear();
  });
  tearDown(() => AppColors.use(AppPalette.light));

  testWidgets('a new phone starts on today, with nothing moving', (tester) async {
    await tester.pumpWidget(app());
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('winter'), findsOneWidget);
    expect(fading, findsNothing);
    expect(arrival.motion.value, 1);
    expect(store.lastScene, 'winter');
  });

  testWidgets('opened after a change: the last place, then today’s, in 0.6 s, once',
      (tester) async {
    await store.rememberScene('christmas');
    await tester.pumpWidget(app());
    expect(find.text('christmas'), findsOneWidget);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 599));
    expect(find.text('christmas'), findsOneWidget);

    // One frame to take the picture of the page, one for the new scene.
    await tester.pump(const Duration(milliseconds: 2));
    await tester.pump();
    expect(find.text('winter'), findsOneWidget);
    expect(fading, findsOneWidget);
    expect(arrival.motion.value, 0);
    expect(arrival.farOffset, 24);
    expect(store.lastScene, 'winter');

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // The left shore first.
    expect(arrival.leftShore, greaterThan(0.5));
    expect(arrival.rightShore, closeTo(0, 0.02));
    await tester.pump(const Duration(milliseconds: 210));
    expect(arrival.leftShore, 1);
    expect(arrival.rightShore, inExclusiveRange(0, 1));
    expect(fading, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(fading, findsNothing);
    expect(arrival.motion.value, 1);
    expect(tester.binding.transientCallbackCount, 0);

    // The next time the app opens it is there already.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app());
    expect(find.text('winter'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
    expect(fading, findsNothing);
  });

  testWidgets('«reduce motion»: only the fade, as long as ever', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await store.rememberScene('christmas');
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 601));
    await tester.pump();
    expect(find.text('winter'), findsOneWidget);
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(fading, findsOneWidget);
      expect(arrival.motion.value, 1);
    }
    await tester.pump(const Duration(milliseconds: 101));
    await tester.pump();
    expect(fading, findsNothing);
  });

  testWidgets('a page without a landscape is not kept in the old season', (tester) async {
    await store.rememberScene('christmas');
    await tester.pumpWidget(app(page: const _Probe()));
    await tester.pump(const Duration(seconds: 11));
    expect(find.text('christmas'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('winter'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('closed while it waits or while it moves: nothing is left behind', (tester) async {
    await store.rememberScene('christmas');
    await tester.pumpWidget(app());
    await tester.pumpWidget(const SizedBox());
    expect(store.lastScene, 'christmas');

    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 601));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(arrival.motion.value, inExclusiveRange(0, 1));
    await tester.pumpWidget(const SizedBox());
    expect(arrival.motion.value, 1);
  });

  testWidgets('in the real page: it fades though the page was changing in that moment',
      (tester) async {
    await store.rememberScene('christmas');
    late StateSetter change;
    await tester.pumpWidget(app(
      page: MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(builder: (context, setState) {
            change = setState;
            return const _Island();
          }),
        ),
      ),
    ));
    await tester.pump();
    change(() {});
    await tester.pump(const Duration(milliseconds: 601));
    await tester.pump();
    expect(find.text('winter'), findsOneWidget);
    expect(fading, findsOneWidget);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(fading, findsNothing);
  });

  testWidgets('back from the background on another day: it fades then, not out of sight',
      (tester) async {
    var now = DateTime(2027, 1, 6, 23, 50);
    await tester.pumpWidget(PhonePalette(clock: () => now, builder: (_) => const _Island()));
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    now = DateTime(2027, 1, 7, 8);
    await tester.pump(const Duration(minutes: 11));
    expect(AppColors.scene.scene, IslandScene.christmas);
    for (final state in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(find.text('winter'), findsOneWidget);
    expect(fading, findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(fading, findsNothing);
  });

  testWidgets('a scene that no longer has that name counts as none', (tester) async {
    await store.rememberScene('someOldScene');
    await tester.pumpWidget(app());
    expect(find.text('winter'), findsOneWidget);
  });

  test('the last scene is kept on the phone and forgotten at sign-out', () async {
    final preferences = await SharedPreferences.getInstance();
    await store.rememberScene('autumn');
    expect(preferences.getString(FestiveBackgroundsStore.lastSceneKey), 'autumn');
    await store.clear();
    expect(store.lastScene, isNull);
    expect(preferences.containsKey(FestiveBackgroundsStore.lastSceneKey), isFalse);
  });

  testWidgets('while it moves: hill and sun in their place, the shores under the horizon',
      (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 300);
    addTearDown(tester.view.reset);
    addTearDown(() => arrival.motion.value = 1);
    for (final scene in IslandScene.values) {
      final palette = ScenePalette.of(scene, dark: false);
      Future<Color Function(int x, int y)> picture(double motion) async {
        arrival.motion.value = motion;
        await tester.pumpWidget(Align(
          alignment: Alignment.topLeft,
          child: IslandLandscape(
              height: 260, horizon: 200, sun: const Offset(195, 60), scene: palette),
        ));
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.descendant(
            of: find.byType(IslandLandscape), matching: find.byType(RepaintBoundary)));
        final bytes = (await tester.runAsync(() async => (await boundary.toImage())
            .toByteData(format: ui.ImageByteFormat.rawStraightRgba)))!;
        return (x, y) => Color(0xFF000000 | (bytes.getUint32((y * 390 + x) * 4) >> 8));
      }

      final start = await picture(0), end = await picture(1);
      final hill = {palette[SceneInk.hill], palette[SceneInk.hillShade]};
      expect(hill, contains(start(60, 180)), reason: '${scene.name}: the hill of the quokka');
      expect(start(195, 45), end(195, 45), reason: '${scene.name}: the sun');
      expect(start(100, 230), end(100, 230), reason: '${scene.name}: the water');
      expect(start(384, 195), isNot(end(384, 195)), reason: '${scene.name}: the right shore');
    }
  });
}
