import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../design_system/island/island_scene_calendar.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../features/language/data/language_store.dart';
import '../../features/settings/data/festive_backgrounds_store.dart';
import '../../features/territory/domain/territory.dart';

/// Keeps [AppColors] on the palette of the phone's light or dark setting and on
/// the island's scene of the day.
///
/// Widgets read their colours through AppColors, without a BuildContext, so
/// the palette is chosen here from the same value MaterialApp uses for
/// `ThemeMode.system`. When the phone switches while the app is open, or the
/// scene does (midnight, back in the foreground, another country, the
/// «Sfondi delle feste» switch), every element below is rebuilt at once: no
/// page keeps a colour of the other one.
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

class _PhonePaletteState extends State<PhonePalette> with WidgetsBindingObserver {
  AppPalette? _palette;
  IslandScene? _scene;
  Timer? _midnight;

  DateTime _now() => (widget.clock ?? PhonePalette.debugClock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    LanguageStore.instance.addListener(_refresh);
    FestiveBackgroundsStore.instance.addListener(_refresh);
    _use();
    _armMidnight();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    FestiveBackgroundsStore.instance.removeListener(_refresh);
    LanguageStore.instance.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Whether the palette or the scene changed.
  bool _use() {
    final palette = AppColors.paletteFor(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    final scene = islandSceneFor(
      _now(),
      countryCode: currentTerritory().countryCode,
      holidays: FestiveBackgroundsStore.instance.enabled,
    );
    if (identical(palette, _palette) && scene == _scene) return false;
    _palette = palette;
    _scene = scene;
    AppColors.use(
      palette,
      scene: ScenePalette.of(scene, dark: palette.brightness == Brightness.dark),
    );
    return true;
  }

  void _armMidnight() {
    _midnight?.cancel();
    final now = _now();
    final next = DateTime(now.year, now.month, now.day + 1);
    // A second of margin, so the clock is surely past midnight when it fires.
    _midnight = Timer(next.difference(now) + const Duration(seconds: 1), () {
      if (!mounted) return;
      _refresh();
      _armMidnight();
    });
  }

  @override
  void didChangePlatformBrightness() => _refresh();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    _refresh();
    _armMidnight();
  }

  void _refresh() {
    if (!mounted || !_use()) return;
    setState(() {});
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
