import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/scene_palettes.dart';

/// A cake with a candle for each year (nine at most) that go out one by one,
/// from the left, each leaving a thread of smoke.
class BirthdayCake extends StatelessWidget {
  const BirthdayCake(
      {super.key,
      required this.time,
      required this.scene,
      required this.smoke,
      required this.years});

  final Animation<double> time;
  final ScenePalette scene;

  /// Seen on the page behind the cake, by day and by night.
  final Color smoke;
  final int years;

  static const _size = Size(230, 168);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: _size,
            painter: _CakePainter(time, scene, smoke, years.clamp(1, 9)),
          ),
        ),
      );
}

/// When the candle at [index] of [count] goes out, in parts of the whole time.
@visibleForTesting
double candleOutAt(int index, int count) => .34 + .42 * (count == 1 ? 0 : index / (count - 1));

class _CakePainter extends CustomPainter {
  _CakePainter(this.time, this.scene, this.smokeColor, this.candles) : super(repaint: time);

  final Animation<double> time;
  final ScenePalette scene;
  final Color smokeColor;
  final int candles;

  static const _candleInks = [
    SceneInk.partyBlue, SceneInk.partyYellow, SceneInk.partyGreen, SceneInk.partyPink, //
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.width / 2;
    void box(double left, double top, double width, double height, SceneInk ink, [double r = 6]) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(left, top, width, height), Radius.circular(r)),
          Paint()..color = scene[ink],
        );

    /// Cream on a layer: a band and its drops.
    void cream(double left, double top, double width) {
      box(left, top, width, 13, SceneInk.cream);
      final drops = (width / 18).round();
      for (var index = 0; index < drops; index++) {
        final x = left + width * (index + .5) / drops;
        box(x - 5.5, top + 4, 11, index.isEven ? 19 : 14, SceneInk.cream, 5.5);
      }
    }

    // The plate, the two layers.
    box(middle - 108, 156, 216, 9, SceneInk.white, 4.5);
    box(middle - 92, 104, 184, 53, SceneInk.cake);
    cream(middle - 92, 104, 184);
    box(middle - 64, 62, 128, 43, SceneInk.partyPink);
    cream(middle - 64, 62, 128);
    for (var index = 0; index < 7; index++) {
      final dot = Paint()..color = scene[_candleInks[index % 4]];
      canvas.drawCircle(Offset(middle - 78 + index * 26, 141), 4, dot);
    }

    final t = time.value;
    for (var index = 0; index < candles; index++) {
      final x = candles == 1 ? middle : middle - 50 + 100 * index / (candles - 1);
      box(x - 3, 38, 6, 26, _candleInks[index % 4], 2);
      canvas.drawLine(
        Offset(x, 38),
        Offset(x, 33),
        Paint()
          ..strokeWidth = 1.4
          ..color = scene[SceneInk.hillShade],
      );
      final gone = (t - candleOutAt(index, candles)) / .035;
      if (gone < 1) {
        // The breath bends it, then it is gone.
        final breath = gone.clamp(0.0, 1.0);
        final dance = math.sin(t * math.pi * 60 + index * 2.1) * .06;
        canvas
          ..save()
          ..translate(x, 34)
          ..rotate(dance + breath * 1.1)
          ..scale(1 - breath * .8, (1 - breath) * (1 + dance));
        canvas.drawCircle(const Offset(0, -8), 15,
            Paint()..color = scene[SceneInk.light].withValues(alpha: .3 * (1 - breath)));
        void flame(double r, SceneInk ink) => canvas.drawPath(
              Path()
                ..moveTo(0, -r * 2.7)
                ..cubicTo(r * .5, -r * 1.7, r, -r * 1.2, r, -r * .75)
                ..cubicTo(r, r * .3, -r, r * .3, -r, -r * .75)
                ..cubicTo(-r, -r * 1.2, -r * .5, -r * 1.7, 0, -r * 2.7)
                ..close(),
              Paint()..color = scene[ink],
            );
        flame(6.4, SceneInk.lightOrange);
        flame(3.4, SceneInk.light);
        canvas.restore();
      }
      final smoke = (t - candleOutAt(index, candles) - .02) / .16;
      if (smoke > 0 && smoke < 1) {
        final paint = Paint()..color = smokeColor.withValues(alpha: .34 * (1 - smoke));
        for (var puff = 0; puff < 3; puff++) {
          final up = smoke * 26 - puff * 7;
          if (up <= 0) continue;
          canvas.drawCircle(
              Offset(x + math.sin(up * .3 + puff) * 3, 32 - up), 1.6 + up * .09, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CakePainter old) =>
      old.scene != scene || old.smokeColor != smokeColor || old.candles != candles;
}
