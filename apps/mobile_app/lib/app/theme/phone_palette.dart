import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../design_system/island/island_scene_calendar.dart';
import '../../design_system/island/scene_arrival.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../features/language/data/language_store.dart';
import '../../features/pets/application/birthday_scene.dart';
import '../../features/pets/data/pet_demo_store.dart';
import '../../features/settings/data/festive_backgrounds_store.dart';
import '../../features/settings/data/theme_choice_store.dart';
import '../../features/territory/domain/territory.dart';

/// Keeps [AppColors] on the palette of the chosen theme («Tema» in Settings: like
/// the phone, light or dark) and on the island's scene of the day.
///
/// Widgets read their colours through AppColors, without a BuildContext, so
/// the palette is chosen here and MaterialApp follows it (app.dart). When the
/// phone switches while the app is open, the owner picks another theme, or the
/// scene moves on (midnight, back in the foreground, another country, the
/// «Sfondi delle feste» switch), every element below is rebuilt at once: no
/// page keeps a colour of the other one.
///
/// A new scene fades in over the old one in 0.6 s ([SceneArrival]), once: also
/// when it came while the app was closed, for then the app opens on the last
/// scene seen and moves to today's as soon as a landscape is on the screen.
class PhonePalette extends StatefulWidget {
  const PhonePalette({super.key, required this.builder, this.clock});

  /// Builds the app (its MaterialApp) on the palette in use.
  final WidgetBuilder builder;

  /// Only for tests: the phone's clock otherwise.
  final DateTime Function()? clock;

  /// Set by a test or a preview of a season; null for the phone's clock.
  @visibleForTesting
  static DateTime Function()? debugClock;

  @override
  State<PhonePalette> createState() => _PhonePaletteState();
}

class _PhonePaletteState extends State<PhonePalette>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  /// The old place stays this long in sight once the page with it has come in.
  static const _pause = Duration(milliseconds: 600);

  /// When no landscape comes (the app opened on another page), it is not waited for.
  static const _patience = Duration(seconds: 12);

  AppPalette? _palette;
  IslandScene? _scene;
  Timer? _nextScene;

  /// Running while the app is still on the last scene seen, not on today's.
  Timer? _departure;

  final _page = GlobalKey();

  /// The app as it was before the change, fading out over the new one.
  final _before = ValueNotifier<ui.Image?>(null);

  /// It lasts the same with «reduce motion» on: a fade is what is left then.
  late final _fade = AnimationController(
    vsync: this,
    duration: SceneArrival.duration,
    animationBehavior: AnimationBehavior.preserve,
  );

  bool _moving = false;

  DateTime _now() => (widget.clock ?? PhonePalette.debugClock ?? DateTime.now)();

  AppPalette _paletteInUse() => AppColors.paletteFor(
        ThemeChoiceStore.instance.brightnessOn(
          WidgetsBinding.instance.platformDispatcher.platformBrightness,
        ),
      );

  IslandScene _sceneOfToday() {
    final now = _now();
    return islandSceneFor(
      now,
      countryCode: currentTerritory().countryCode,
      holidays: FestiveBackgroundsStore.instance.enabled,
      birthday: _petsKnown
          ? isBirthdayOfAPet(now)
          : FestiveBackgroundsStore.instance.lastScene == IslandScene.birthday.name,
    );
  }

  /// The animals are read from the phone after the first page: until then the
  /// birthday of a moment ago stays, instead of going away and coming back.
  bool _petsKnown = PetDemoStore.instance.list().isNotEmpty;

  /// They may be read during a build: the change waits for its end.
  void _onPets() {
    _petsKnown = true;
    if (!mounted || _departure != null || _sceneOfToday() == _scene) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _refresh())
      ..scheduleFrame();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    LanguageStore.instance.addListener(_refresh);
    FestiveBackgroundsStore.instance.addListener(_refresh);
    PetDemoStore.changes.addListener(_onPets);
    ThemeChoiceStore.instance.addListener(_refresh);
    _fade
      ..addListener(_onFade)
      ..addStatusListener(_onFadeStatus);
    final today = _sceneOfToday();
    final last = IslandScene.values.asNameMap()[FestiveBackgroundsStore.instance.lastScene];
    _use(_paletteInUse(), last ?? today);
    if (last == null || last == today) {
      unawaited(FestiveBackgroundsStore.instance.rememberScene(today.name));
    } else {
      _departure = Timer(_patience, _depart);
      SceneArrival.instance.whenSeen(() {
        if (!mounted || _departure == null) return;
        _departure!.cancel();
        _departure = Timer(_pause, _depart);
      });
    }
    _armNextScene();
  }

  @override
  void dispose() {
    _nextScene?.cancel();
    _departure?.cancel();
    SceneArrival.instance
      ..forget()
      ..motion.value = 1;
    _fade.dispose();
    _before.value?.dispose();
    _before.dispose();
    ThemeChoiceStore.instance.removeListener(_refresh);
    FestiveBackgroundsStore.instance.removeListener(_refresh);
    PetDemoStore.changes.removeListener(_onPets);
    LanguageStore.instance.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _use(AppPalette palette, IslandScene scene) {
    _palette = palette;
    _scene = scene;
    AppColors.use(
      palette,
      scene: ScenePalette.of(scene, dark: palette.brightness == Brightness.dark),
    );
  }

  void _depart() {
    SceneArrival.instance.forget();
    // Right after a frame, when the page can be taken as it is on the screen.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _departure = null;
        _refresh();
      })
      ..scheduleFrame();
  }

  void _armNextScene() {
    _nextScene?.cancel();
    final now = _now();
    final hour = sceneHours.where((hour) => hour > now.hour).firstOrNull ?? 24;
    final next = DateTime(now.year, now.month, now.day, hour);
    // A second of margin, so the clock is surely past the hour when it fires.
    _nextScene = Timer(next.difference(now) + const Duration(seconds: 1), () {
      if (!mounted) return;
      // With the app out of sight the change waits for its return.
      final state = WidgetsBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) _refresh();
      _armNextScene();
    });
  }

  @override
  void didChangePlatformBrightness() => _refresh();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    _petsKnown = true;
    _refresh();
    _armNextScene();
  }

  void _refresh() {
    if (!mounted) return;
    final palette = _paletteInUse();
    final scene = _departure == null ? _sceneOfToday() : _scene!;
    final arrives = scene != _scene;
    if (!arrives && identical(palette, _palette)) return;
    final before = arrives ? _photograph() : null;
    _use(palette, scene);
    setState(() {});
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    if (!arrives) return;
    unawaited(FestiveBackgroundsStore.instance.rememberScene(scene.name));
    if (before != null) _arrive(before);
  }

  /// The page as it is on the screen; null when there is nothing to fade from.
  ui.Image? _photograph() {
    final page = _page.currentContext?.findRenderObject();
    if (page is! RenderRepaintBoundary || !page.hasSize || page.size.isEmpty) return null;
    // Asked in the middle of a frame: the last one is not there to be taken.
    if (kDebugMode && page.debugNeedsPaint) return null;
    try {
      return page.toImageSync(pixelRatio: View.of(context).devicePixelRatio);
    } catch (_) {
      // The colours change at once, as they would without a fade.
      return null;
    }
  }

  void _arrive(ui.Image before) {
    final features = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures;
    _moving = !features.disableAnimations && !features.reduceMotion;
    _fade.stop();
    final old = _before.value;
    _before.value = before;
    old?.dispose();
    _fade.value = 0;
    SceneArrival.instance.motion.value = _moving ? 0 : 1;
    // The first frame builds every page again: the 0.6 s start after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_fade.forward(from: 0));
    });
  }

  void _onFade() {
    if (_moving) SceneArrival.instance.motion.value = _fade.value;
  }

  void _onFadeStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final before = _before.value;
    _before.value = null;
    // Still in the tree until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => before?.dispose());
  }

  @override
  Widget build(BuildContext context) => Stack(
        textDirection: TextDirection.ltr,
        fit: StackFit.passthrough,
        children: [
          RepaintBoundary(key: _page, child: widget.builder(context)),
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: ValueListenableBuilder<ui.Image?>(
                  valueListenable: _before,
                  builder: (context, before, _) => before == null
                      ? const SizedBox.shrink()
                      : RawImage(
                          image: before,
                          fit: BoxFit.fill,
                          opacity: ReverseAnimation(_fade),
                        ),
                ),
              ),
            ),
          ),
        ],
      );
}
