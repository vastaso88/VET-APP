import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/scene_palettes.dart';

/// Confetti that fall once over the whole page, turning as they go.
class BirthdayConfetti extends StatelessWidget {
  const BirthdayConfetti({super.key, required this.time, required this.scene});

  final Animation<double> time;
  final ScenePalette scene;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(child: CustomPaint(painter: _ConfettiPainter(time, scene))),
        ),
      );
}

class _Piece {
  _Piece(math.Random random, int index)
      : x = random.nextDouble(),
        start = random.nextDouble() * .62 - .12,
        fall = .26 + random.nextDouble() * .16,
        sway = 10 + random.nextDouble() * 22,
        turn = random.nextDouble() * math.pi * 2,
        size = 6 + random.nextDouble() * 5,
        round = index % 4 == 0,
        ink = _inks[index % _inks.length];

  static const _inks = [
    SceneInk.partyPink, SceneInk.partyYellow, SceneInk.partyBlue, SceneInk.partyGreen, //
    SceneInk.hill,
  ];

  /// Across the page, 0 to 1.
  final double x;

  /// When it enters and how long it falls, in parts of the whole time.
  final double start;
  final double fall;
  final double sway;
  final double turn;
  final double size;
  final bool round;
  final SceneInk ink;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.time, this.scene) : super(repaint: time);

  final Animation<double> time;
  final ScenePalette scene;

  static final _pieces = () {
    final random = math.Random(7);
    return [for (var index = 0; index < 90; index++) _Piece(random, index)];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    for (final piece in _pieces) {
      final way = (time.value - piece.start) / piece.fall;
      if (way <= 0 || way >= 1) continue;
      final spin = piece.turn + way * math.pi * 7;
      canvas
        ..save()
        ..translate(
          piece.x * size.width + math.sin(spin * .6) * piece.sway,
          -20 + way * (size.height + 40),
        )
        ..rotate(piece.turn + way * 3)
        // Seen edge on and flat by turns, like paper in the air.
        ..scale(1, math.cos(spin).abs() * .85 + .15);
      final paint = Paint()..color = scene[piece.ink];
      if (piece.round) {
        canvas.drawCircle(Offset.zero, piece.size * .5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: piece.size * 1.5, height: piece.size * .8),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.scene != scene;
}
