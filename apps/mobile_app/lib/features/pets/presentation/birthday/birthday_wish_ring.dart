import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../design_system/tokens/scene_palettes.dart';

/// The wish written in a circle around the photo, its letters coming in one by
/// one and a light running over them; small stars close the circle. Words that
/// a circle cannot hold (a very long name) go straight below the photo.
class BirthdayWishRing extends StatefulWidget {
  const BirthdayWishRing({
    super.key,
    required this.wish,
    required this.time,
    required this.scene,
    required this.side,
    required this.child,
  });

  final String wish;
  final Animation<double> time;
  final ScenePalette scene;
  final double side;

  /// The photo, in the middle.
  final Widget child;

  @override
  State<BirthdayWishRing> createState() => _BirthdayWishRingState();
}

class _BirthdayWishRingState extends State<BirthdayWishRing> {
  static const _largest = 34.0;
  static const _smallest = 19.0;

  /// How much of the circle the words may take.
  static const _widest = math.pi * 1.72;

  List<TextPainter> _letters = const [];
  double _angle = 0;

  double get _radius => widget.side / 2 - _largest * .75;

  static double _angleOf(List<TextPainter> letters, double radius) =>
      letters.fold<double>(0, (sum, letter) => sum + letter.width) / radius;

  @override
  void initState() {
    super.initState();
    _layOut();
  }

  @override
  void didUpdateWidget(BirthdayWishRing old) {
    super.didUpdateWidget(old);
    if (old.wish != widget.wish || old.side != widget.side) _layOut();
  }

  void _layOut() {
    _forget();
    for (var size = _largest; size >= _smallest; size -= 1) {
      final letters = [
        for (final letter in widget.wish.characters)
          TextPainter(
            text: TextSpan(
              text: letter,
              style: TextStyle(
                fontFamily: AppTextStyles.serif,
                fontWeight: FontWeight.w600,
                fontSize: size,
                height: 1,
                // Any full colour: the light that runs over the words gives them theirs.
                color: widget.scene.onSky,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout(),
      ];
      final angle = _angleOf(letters, _radius);
      if (angle <= _widest) {
        _letters = letters;
        _angle = angle;
        return;
      }
      for (final letter in letters) {
        letter.dispose();
      }
    }
  }

  void _forget() {
    for (final letter in _letters) {
      letter.dispose();
    }
    _letters = const [];
  }

  @override
  void dispose() {
    _forget();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final round = _letters.isNotEmpty;
    return Semantics(
      header: true,
      label: widget.wish,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: widget.side,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: widget.time,
                      builder: (context, child) => ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (bounds) => SweepGradient(
                          colors: birthdayWishColors(dark: widget.scene.night),
                          stops: const [0, .22, .40, .46, .52, .75, 1],
                          transform: GradientRotation(widget.time.value * math.pi * 8),
                        ).createShader(bounds),
                        child: child,
                      ),
                      child: CustomPaint(
                        painter: _RingPainter(
                            _letters, _angle, _radius, widget.scene.onSky, widget.time),
                      ),
                    ),
                  ),
                ),
                widget.child,
              ],
            ),
          ),
          if (!round)
            Text(
              widget.wish,
              textAlign: TextAlign.center,
              style: AppTextStyles.heading.copyWith(color: widget.scene.onSky),
            ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.letters, this.angle, this.radius, this.color, this.time) : super(repaint: time);

  final List<TextPainter> letters;
  final double angle;
  final double radius;
  final Color color;
  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    var at = -angle / 2;
    for (final (index, letter) in letters.indexed) {
      final half = letter.width / radius / 2;
      // Each one jumps in a moment after the one before.
      final come = ((time.value - index * .0035) / .035).clamp(0.0, 1.0);
      if (come > 0) {
        canvas
          ..save()
          ..rotate(at + half)
          ..translate(0, -radius)
          ..scale(Curves.easeOutBack.transform(come));
        letter.paint(canvas, Offset(-letter.width / 2, -letter.height / 2));
        canvas.restore();
      }
      at += half * 2;
    }
    final free = math.pi * 2 - angle, count = (free * radius / 34).floor();
    for (var index = 1; index <= count; index++) {
      canvas
        ..save()
        ..rotate(angle / 2 + free * index / (count + 1))
        ..translate(0, -radius);
      final twinkle = .75 + .25 * math.sin(time.value * math.pi * 16 + index * 1.9);
      _star(canvas, (index.isOdd ? 9 : 6) * twinkle);
      canvas.restore();
    }
  }

  void _star(Canvas canvas, double r) => canvas.drawPath(
        Path()
          ..moveTo(0, -r)
          ..quadraticBezierTo(r * .16, -r * .16, r, 0)
          ..quadraticBezierTo(r * .16, r * .16, 0, r)
          ..quadraticBezierTo(-r * .16, r * .16, -r, 0)
          ..quadraticBezierTo(-r * .16, -r * .16, 0, -r)
          ..close(),
        Paint()..color = color,
      );

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.letters != letters || old.angle != angle || old.radius != radius || old.color != color;
}
