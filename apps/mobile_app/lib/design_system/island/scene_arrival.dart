import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// The moment the island reaches a new place, once for every change of scene:
/// the app fades from the old colours to the new ones (lib/app/theme/
/// phone_palette.dart) while, in every landscape, the far hills slide in and the
/// two shores rise from the horizon, the left one first. The sun, its way and
/// the quokka's hill never move. Nothing here runs between one change and the next.
class SceneArrival {
  SceneArrival._();

  static final SceneArrival instance = SceneArrival._();

  /// Of the whole change.
  static const duration = Duration(milliseconds: 600);

  /// How far the hills slide.
  static const slide = 24.0;

  /// 0 when the new scene has just come, 1 when everything is in its place.
  final ValueNotifier<double> motion = ValueNotifier(1);

  VoidCallback? _onLandscape;

  /// Calls [then], once, after the next frame that has a landscape on it.
  void whenSeen(VoidCallback then) => _onLandscape = then;

  void forget() => _onLandscape = null;

  /// Told by every landscape that is built.
  void landscapeBuilt() {
    final then = _onLandscape;
    if (then == null) return;
    _onLandscape = null;
    SchedulerBinding.instance.addPostFrameCallback((_) => then());
  }

  /// How much of the slide is left, in units of the drawing.
  double get farOffset => slide * (1 - Curves.easeOutCubic.transform(motion.value));

  /// How far up each shore is, 0 to 1: 400 of the 600 ms each.
  double get leftShore => const Interval(0, 2 / 3, curve: Curves.easeOutCubic).transform(motion.value);
  double get rightShore =>
      const Interval(1 / 3, 1, curve: Curves.easeOutCubic).transform(motion.value);
}
