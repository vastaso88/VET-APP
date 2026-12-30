import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import 'scene_arrival.dart';
import 'svg_path.dart';

/// The halo of the sun, for a disc of 1.
const islandSunHalo = 1.4;

/// The width the drawings were made for.
const islandDesignWidth = 390.0;

/// The way of the sun over Home: half an oval on the horizon, from 6:00 (left)
/// to 22:00 (right). What is gone is a full line, what is to come is dotted.
class IslandDayArc {
  const IslandDayArc({required this.radiusX, required this.radiusY, required this.at});

  /// 6:00 is 0, 22:00 is 1; earlier and later hours stay at the two ends.
  static double fractionOf(int minuteOfDay) => ((minuteOfDay - 6 * 60) / (16 * 60)).clamp(0.0, 1.0);

  final double radiusX;
  final double radiusY;

  /// Where the sun is now, 0 to 1.
  final double at;

  /// The point of the arc at [fraction], from its centre on the horizon. Fuller
  /// than an oval, so that the sun stays clear of what is written inside it.
  Offset point(double fraction) {
    double full(double value) => value.sign * math.pow(value.abs(), 0.8).toDouble();
    return Offset(-radiusX * full(math.cos(math.pi * fraction)),
        -radiusY * full(math.sin(math.pi * fraction)));
  }

  Path _path(double from, double to, Offset centre) {
    final path = Path();
    const steps = 96;
    for (var i = 0; i <= steps; i++) {
      final at = centre + point(from + (to - from) * i / steps);
      i == 0 ? path.moveTo(at.dx, at.dy) : path.lineTo(at.dx, at.dy);
    }
    return path;
  }

  @override
  bool operator ==(Object other) =>
      other is IslandDayArc &&
      other.radiusX == radiusX &&
      other.radiusY == radiusY &&
      other.at == at;

  @override
  int get hashCode => Object.hash(radiusX, radiusY, at);
}

/// What of a landscape is painted. The two halves are the pictures of the
/// phone's «Oggi» widget, which draws the way of the sun between them.
enum IslandLayers {
  all,

  /// Sky, far hills and sun.
  behind,

  /// Water and shores, on nothing.
  front;

  bool get hasSky => this != front;
  bool get hasShores => this != behind;
}

/// The landscape of the season: sky, sun or moon, far hills, water and the two
/// shores. A still picture (it is painted again only when the scene, the theme
/// or the size changes; [SceneArrival] moves it for the 0.6 s of a new scene)
/// that says nothing to a screen reader.
///
/// Everything is placed from the horizon, so the same scene serves Home, the
/// low headers and the strip at the foot of the opening page.
class IslandLandscape extends StatelessWidget {
  const IslandLandscape({
    super.key,
    required this.height,
    required this.horizon,
    this.shoreScale = 1,
    this.sun,
    this.sunRadius = 26,
    this.dayArc,
    this.decorated = false,
    this.words = const [],
    this.leftShore = true,
    this.sky,
    this.far,
    this.scene,
    this.layers = IslandLayers.all,
  });

  final double height;

  /// Distance of the horizon from the top.
  final double horizon;

  /// Size of what stands on the two shores (1 on Home, less in low headers).
  final double shoreScale;

  /// Centre of the sun, or of the moon by night; no sun when null. The width is
  /// that of the drawing (390).
  final Offset? sun;
  final double sunRadius;

  /// The way of the sun, centred on the horizon; it places the sun by itself.
  final IslandDayArc? dayArc;

  /// Clouds, snow, stars, petals, leaves and bats, as on Home.
  final bool decorated;

  /// Where something is written on the landscape: nothing small of the sky
  /// falls there, for it would look like a stain on the letters.
  final List<Rect> words;

  /// Where the flakes, stars, petals, leaves or bats that [decorated] draws
  /// stand on a landscape [width] wide.
  @visibleForTesting
  static List<Rect> specks(
    IslandScene scene, {
    required double width,
    required double horizon,
    double shoreScale = 1,
    List<Rect> words = const [],
  }) =>
      [
        for (final (_, at) in _marksOn(scene,
            width: width, horizon: horizon, shoreScale: shoreScale, words: words))
          at,
      ];

  static List<(_SkyMark, Rect)> _marksOn(
    IslandScene scene, {
    required double width,
    required double horizon,
    required double shoreScale,
    required List<Rect> words,
  }) =>
      [
        for (final mark in _skyMarks(scene))
          (
            mark,
            Rect.fromCircle(
              center: Offset(
                  mark.x * width / islandDesignWidth, horizon + (mark.y - 262) * shoreScale),
              radius: mark.radius * shoreScale,
            ),
          ),
      ].where((mark) => !words.any(mark.$2.inflate(3).overlaps)).toList();

  final bool leftShore;

  /// In place of the scene's sky (the petrol of the opening page).
  final Color? sky;

  /// In place of the far island of the neutral scene, when [sky] is dark.
  final Color? far;

  /// The scene in use when null.
  final ScenePalette? scene;

  final IslandLayers layers;

  @override
  Widget build(BuildContext context) {
    SceneArrival.instance.landscapeBuilt();
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: CustomPaint(
            painter: _LandscapePainter(
              scene: scene ?? AppColors.scene,
              horizon: horizon,
              shoreScale: shoreScale,
              sun: sun,
              sunRadius: sunRadius,
              dayArc: dayArc,
              decorated: decorated,
              words: words,
              leftShore: leftShore,
              sky: sky,
              far: far,
              layers: layers,
            ),
          ),
        ),
      ),
    );
  }
}

/// Only the bank in front of the quokka, over its chin: laid on the landscape
/// after the face, with the same [scale]. The horizon is 30 (times the scale)
/// from its top.
class IslandFrontBank extends StatelessWidget {
  const IslandFrontBank({super.key, this.scale = 1});

  final double scale;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size(130 * scale, 46 * scale),
          painter: _BankPainter(AppColors.scene, scale),
        ),
      );
}

class _LandscapePainter extends CustomPainter {
  _LandscapePainter({
    required this.scene,
    required this.horizon,
    required this.shoreScale,
    required this.sun,
    required this.sunRadius,
    required this.dayArc,
    required this.decorated,
    required this.words,
    required this.leftShore,
    required this.sky,
    required this.far,
    required this.layers,
  }) : super(repaint: SceneArrival.instance.motion);

  final ScenePalette scene;
  final double horizon;
  final double shoreScale;
  final Offset? sun;
  final double sunRadius;
  final IslandDayArc? dayArc;
  final bool decorated;
  final List<Rect> words;
  final bool leftShore;
  final Color? sky;
  final Color? far;
  final IslandLayers layers;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final wide = size.width / islandDesignWidth;
    final pen = _Pen(canvas, scene);
    if (layers.hasSky) _paintSky(canvas, size, pen, wide);
    if (layers.hasShores) _paintShores(canvas, size, pen, wide);
    canvas.restore();
  }

  void _paintSky(Canvas canvas, Size size, _Pen pen, double wide) {
    final arrival = SceneArrival.instance;
    canvas.drawRect(Offset.zero & size, Paint()..color = sky ?? scene.sky);

    if (decorated) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, horizon),
          width: 500 * wide,
          height: 128 * shoreScale,
        ),
        Paint()..color = scene[SceneInk.glow],
      );
      pen.at(0, horizon, wide, shoreScale, () {
        canvas.translate(0, -262);
        _skyDecor(pen);
      });
      for (final (mark, at) in IslandLandscape._marksOn(scene.scene,
          width: size.width, horizon: horizon, shoreScale: shoreScale, words: words)) {
        pen.at(at.center.dx, at.center.dy, shoreScale, shoreScale, () => mark.draw(pen));
      }
    }
    pen.at(-arrival.farOffset * wide, horizon, wide, shoreScale, () => _far(pen, far));
    if (dayArc case final arc?) {
      final centre = Offset(size.width / 2, horizon);
      _arc(canvas, arc, centre);
      paintIslandSun(canvas, scene, centre + arc.point(arc.at), sunRadius);
    }
    if (sun case final sun?) paintIslandSun(canvas, scene, Offset(sun.dx * wide, sun.dy), sunRadius);
  }

  void _paintShores(Canvas canvas, Size size, _Pen pen, double wide) {
    final arrival = SceneArrival.instance;
    canvas.drawRect(
      Rect.fromLTRB(0, horizon, size.width, size.height),
      Paint()..color = scene[SceneInk.water],
    );
    pen.at(0, horizon, wide, 1, () => _band(pen));
    if (leftShore) {
      pen.at(0, horizon, shoreScale, shoreScale, () {
        // The hill is there in every scene: only what stands on it rises.
        if (arrival.leftShore < 1) pen.fill(_hillPath, _hillInk(scene.scene));
        pen.risen(arrival.leftShore, () => _left(pen));
      });
    }
    pen.at(size.width - islandDesignWidth * shoreScale, horizon, shoreScale, shoreScale,
        () => pen.risen(arrival.rightShore, () => _right(pen)));
  }

  void _arc(Canvas canvas, IslandDayArc arc, Offset centre) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round
      ..color = scene.onSky;
    if (arc.at > 0) canvas.drawPath(arc._path(0, arc.at, centre), line);
    if (arc.at == 1) return;
    final dot = Paint()..color = scene.onSky;
    final metric = arc._path(arc.at, 1, centre).computeMetrics().first;
    for (var at = 8.0; at < metric.length; at += 10) {
      canvas.drawCircle(metric.getTangentForOffset(at)!.position, 1.6, dot);
    }
  }

  @override
  bool shouldRepaint(_LandscapePainter old) =>
      !identical(old.scene, scene) ||
      old.horizon != horizon ||
      old.shoreScale != shoreScale ||
      old.sun != sun ||
      old.sunRadius != sunRadius ||
      old.dayArc != dayArc ||
      old.decorated != decorated ||
      !listEquals(old.words, words) ||
      old.leftShore != leftShore ||
      old.sky != sky ||
      old.far != far ||
      old.layers != layers;
}

class _BankPainter extends CustomPainter {
  const _BankPainter(this.scene, this.scale);

  final ScenePalette scene;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = _Pen(canvas, scene);
    pen.at(0, 30 * scale, scale, scale, () => _front(pen));
  }

  @override
  bool shouldRepaint(_BankPainter old) => !identical(old.scene, scene) || old.scale != scale;
}

/// The sun with its halo, or the moon when the sky of the scene is dark.
void paintIslandSun(Canvas canvas, ScenePalette scene, Offset centre, double radius) {
  void disc(double dx, double dy, double r, SceneInk ink) => canvas.drawCircle(
      centre + Offset(dx * radius, dy * radius), r * radius, Paint()..color = scene[ink]);
  if (scene.night) {
    disc(0, 0, 1, SceneInk.sun);
    disc(-0.33, -0.3, 0.19, SceneInk.crater);
    disc(0.3, -0.1, 0.11, SceneInk.crater);
    disc(-0.07, 0.4, 0.26, SceneInk.crater);
  } else {
    disc(0, 0, islandSunHalo, SceneInk.halo);
    disc(0, 0, 1, SceneInk.sun);
  }
}

/// Draws with the inks of a scene, in the coordinates of the designer's source.
class _Pen {
  const _Pen(this.canvas, this.scene);

  final Canvas canvas;
  final ScenePalette scene;

  void at(double x, double y, double scaleX, double scaleY, VoidCallback draw) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(scaleX, scaleY);
    draw();
    canvas.restore();
  }

  /// What [draw] puts over the horizon, [up] (0 to 1) of the way out of it.
  void risen(double up, VoidCallback draw) {
    if (up >= 1) return draw();
    canvas.save();
    canvas.clipRect(const Rect.fromLTRB(-_beyond, -_tallest, islandDesignWidth + _beyond, 0));
    canvas.translate(0, _tallest * (1 - up));
    draw();
    canvas.restore();
  }

  void fill(String path, SceneInk ink) =>
      canvas.drawPath(svgPath(path), Paint()..color = scene[ink]);

  void line(String path, SceneInk ink, double width, {double opacity = 1}) => canvas.drawPath(
        svgPath(path),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = scene[ink].withValues(alpha: opacity),
      );

  void dots(List<(double, double, double)> dots, SceneInk ink, [double opacity = 1]) {
    final paint = Paint()..color = scene[ink].withValues(alpha: opacity);
    for (final (x, y, r) in dots) {
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  void box(double x, double y, double w, double h, SceneInk ink, [double radius = 0]) =>
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(radius)),
        Paint()..color = scene[ink],
      );

  void shape(List<(double, double)> points, SceneInk ink) => canvas.drawPath(
        Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true),
        Paint()..color = scene[ink],
      );

  /// Hills far away: high at the sides, low in the middle, where the date is.
  void hollow(double left, double right, double middle, SceneInk ink) => canvas.drawPath(
        Path()
          // Past the two edges too: the hills slide in when the season changes.
          ..moveTo(-_beyond, 0)
          ..lineTo(-_beyond, -left)
          ..lineTo(0, -left)
          ..cubicTo(56, -(left + 14), 120, -(middle + 4), 195, -middle)
          ..cubicTo(270, -(middle - 4), 330, -(right + 16), 390, -right)
          ..lineTo(390 + _beyond, -right)
          ..lineTo(390 + _beyond, 0)
          ..close(),
        Paint()..color = scene[ink],
      );

  void fir(double x, double foot, double h, double w, {bool trunk = false}) {
    if (trunk) box(x - 2, foot - 4, 4, 6, SceneInk.trunk);
    for (final (from, to, width) in const [(0.06, 0.52, 1.0), (0.32, 0.78, 0.76), (0.58, 1.0, 0.52)]) {
      final y1 = foot - h * from, y2 = foot - h * to, half = w * width / 2, d = y1 - y2;
      shape([(x - half, y1), (x, y2), (x + half, y1)], SceneInk.hill);
      shape([
        (x, y2),
        (x + half * .52, y2 + d * .52),
        (x + half * .2, y2 + d * .4),
        (x, y2 + d * .58),
        (x - half * .22, y2 + d * .4),
        (x - half * .52, y2 + d * .52),
      ], SceneInk.snow);
    }
  }

  void house(double x, double foot, double w, double h, SceneInk wall,
      {SceneInk roof = SceneInk.snow, SceneInk? chimney}) {
    final rise = w * .42;
    if (chimney != null) {
      box(x + w * .68, foot - h - rise * .9, 5, 10, chimney);
      box(x + w * .68 - 1, foot - h - rise * .9 - 2, 7, 3, roof, 1.5);
    }
    box(x, foot - h, w, h, wall);
    shape([(x - 3, foot - h + 1), (x + w / 2, foot - h - rise), (x + w + 3, foot - h + 1)], wall);
    canvas.drawPath(
      Path()
        ..moveTo(x - 4, foot - h + 1)
        ..lineTo(x + w / 2, foot - h - rise)
        ..lineTo(x + w + 4, foot - h + 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = scene[roof],
    );
    box(x + w * .18, foot - h * .68, 6.5, 7.5, SceneInk.light, 1);
    if (w >= 24) box(x + w * .82 - 6.5, foot - h * .68, 6.5, 7.5, SceneInk.light, 1);
    box(x + w / 2 - 2.5, foot - 8, 5, 8, SceneInk.door, 1);
  }

  /// A round tree, with a lighter side when [light] is given.
  void tree(double x, double foot, double trunk, double r, SceneInk crown, {SceneInk? light}) {
    canvas.drawLine(
      Offset(x, foot),
      Offset(x, foot - trunk),
      Paint()
        ..strokeWidth = math.max(3, r / 4.5)
        ..strokeCap = StrokeCap.round
        ..color = scene[SceneInk.trunk],
    );
    dots([(x, foot - trunk - r * .55, r)], crown);
    if (light != null) dots([(x - r * .34, foot - trunk - r * .8, r * .46)], light);
  }

  void larch(double x, double foot, double h, double w, SceneInk crown) {
    box(x - 1.5, foot - 5, 3, 7, SceneInk.trunk);
    canvas.drawPath(
      Path()
        ..moveTo(x - w / 2, foot - 4)
        ..quadraticBezierTo(x - w * .16, foot - h * .5, x, foot - h)
        ..quadraticBezierTo(x + w * .16, foot - h * .5, x + w / 2, foot - 4)
        ..close(),
      Paint()..color = scene[crown],
    );
  }

  void flower(double x, double y) {
    dots([(x, y, 3.4)], SceneInk.white);
    dots([(x, y, 1.4)], SceneInk.yellow);
  }

  void egg(double x, double y, SceneInk shell, SceneInk stripes, double r, double degrees) =>
      at(x, y, 1, 1, () {
        canvas.rotate(degrees * math.pi / 180);
        canvas.drawPath(
          Path()
            ..moveTo(0, -r * 1.3)
            ..cubicTo(r * .95, -r * 1.3, r * 1.15, r, 0, r)
            ..cubicTo(-r * 1.15, r, -r * .95, -r * 1.3, 0, -r * 1.3)
            ..close(),
          Paint()..color = scene[shell],
        );
        final line = Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = scene[stripes];
        canvas
          ..drawLine(Offset(-r * .7, -1), Offset(r * .7, -1), line)
          ..drawLine(Offset(-r * .55, 3.5), Offset(r * .55, 3.5), line);
      });

  void pumpkin(double x, double y, double r, {bool face = false}) => at(x, y, 1, 1, () {
        at(0, -r * .78, 1, 1, () => line('M0 0 q2 -6 6 -6', SceneInk.stem, 3));
        Rect oval(double width) =>
            Rect.fromCenter(center: Offset.zero, width: width, height: r * 1.72);
        canvas
          ..drawOval(oval(r * 2.4), Paint()..color = scene[SceneInk.pumpkin])
          ..drawOval(
            oval(r * 1.04),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = math.max(1.2, r / 7)
              ..color = scene[SceneInk.pumpkinShade],
          );
        if (!face) return;
        canvas.drawPath(
          Path()
            ..moveTo(-r * .5, r * .12)
            ..relativeQuadraticBezierTo(r * .5, r * .5, r, 0),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = scene[SceneInk.branch],
        );
        dots([(-r * .42, -r * .25, 2), (r * .42, -r * .25, 2)], SceneInk.branch);
      });

  /// Its knot is at [x], [y]; the string goes down to [toX], [toY].
  void balloon(double x, double y, double r, SceneInk ink, double toX, double toY) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + (toX > x ? -3 : 3), (y + toY) / 2, toX, toY),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = scene[SceneInk.wire],
    );
    shape([(x - 2.4, y + 1.6), (x, y - 1.6), (x + 2.4, y + 1.6)], ink);
    final body = Rect.fromCenter(center: Offset(x, y - r * 1.15), width: r * 2, height: r * 2.35);
    canvas.drawOval(body, Paint()..color = scene[ink]);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x - r * .36, y - r * 1.65), width: r * .42, height: r * .7),
      Paint()..color = scene[SceneInk.white].withValues(alpha: .6),
    );
  }

  /// A cake of two layers with three lit candles, [foot] being its plate.
  void cake(double x, double foot) {
    box(x - 21, foot - 3, 42, 3, SceneInk.white, 1.5);
    box(x - 17, foot - 15, 34, 12, SceneInk.cake, 2);
    box(x - 17, foot - 15, 34, 4.5, SceneInk.cream, 2);
    box(x - 11, foot - 25, 22, 10, SceneInk.partyPink, 2);
    box(x - 11, foot - 25, 22, 4, SceneInk.cream, 2);
    for (final (dx, ink) in const [
      (-6.5, SceneInk.partyBlue), (0.0, SceneInk.partyYellow), (6.5, SceneInk.partyGreen),
    ]) {
      box(x + dx - 1.1, foot - 32, 2.2, 7, ink);
      dots([(x + dx, foot - 34.6, 2.7)], SceneInk.lightOrange);
      dots([(x + dx, foot - 34, 1.4)], SceneInk.light);
    }
  }

  void gift(double x, double foot) {
    box(x - 8, foot - 12, 16, 12, SceneInk.partyBlue, 1.5);
    box(x - 9.5, foot - 15, 19, 5, SceneInk.partyBlue, 1.5);
    box(x - 1.6, foot - 15, 3.2, 15, SceneInk.partyYellow);
    line('M$x ${foot - 15} q-7 -7 -7 -1 M$x ${foot - 15} q7 -7 7 -1', SceneInk.partyYellow, 2);
  }

  void lantern(double x, double y, {double scale = 1, bool glow = true}) => at(x, y, scale, scale, () {
        if (glow) dots(const [(0, 0, 12)], SceneInk.light, .22);
        box(-5, -7, 10, 14, SceneInk.lightOrange, 4);
        box(-2.5, -4, 5, 8, SceneInk.light, 2.5);
      });
}

/// How far the hills are drawn past the two edges.
const _beyond = 26.0;

/// The top of the tallest thing on a shore, from the horizon.
const _tallest = 114.0;

const _hillPath = 'M0 -74 C30 -84 86 -76 100 0 H0 Z';

const _ridgePath = 'M-26 0 V-42 L-19.5 -53.1 L-13 -42 L-6.5 -53.1 L0 -42 L6.5 -58.7 L13 -42 L19.5 -47.5 L26 '
    '-37.6 L32.5 -42.1 L39 -33.5 L45.5 -40.7 L52 -29.8 L58.5 -32.3 L65 -26.3 L71.5 -27.8 L78 '
    '-23.1 L84.5 -25.4 L91 -20.2 L97.5 -19.8 L104 -17.7 L110.5 -16.3 L117 -15.4 L123.5 -13.4 '
    'L130 -13.4 L136.5 -11.8 L143 -11.8 L149.5 -10.4 L156 -10.4 L162.5 -9.4 L169 -9.4 L175.5 '
    '-8.6 L182 -8.6 L188.5 -8.2 L195 -8.2 L201.5 -8 L208 -8 L214.5 -8.2 L221 -8.2 L227.5 -8.6 '
    'L234 -8.6 L240.5 -9.4 L247 -9.4 L253.5 -10.4 L260 -10.4 L266.5 -11.8 L273 -11.8 L279.5 '
    '-13.4 L286 -13.4 L292.5 -16.3 L299 -15.4 L305.5 -19.8 L312 -17.7 L318.5 -25.4 L325 -20.2 '
    'L331.5 -27.8 L338 -23.1 L344.5 -32.3 L351 -26.3 L357.5 -40.7 L364 -29.8 L370.5 -42.1 '
    'L377 -33.5 L383.5 -47.5 L390 -37.6 L396.5 -58.7 L403 -42 L409.5 -53.1 L416 -42 L422.5 '
    '-53.1 L429 -42 V0 Z';

enum _MarkShape { dot, leaf, bat, confetto }

/// Something small in the sky: x, y (the horizon is at 262) and the radius of
/// the circle it stays in.
class _SkyMark {
  const _SkyMark(this.x, this.y, this.radius, this.ink)
      : shape = _MarkShape.dot,
        opacity = 1,
        degrees = 0;

  const _SkyMark.star(this.x, this.y, this.radius)
      : ink = SceneInk.star,
        shape = _MarkShape.dot,
        opacity = .85,
        degrees = 0;

  const _SkyMark.flake(this.x, this.y, this.radius)
      : ink = SceneInk.flake,
        shape = _MarkShape.dot,
        opacity = .95,
        degrees = 0;

  const _SkyMark.leaf(this.x, this.y, this.ink, this.degrees)
      : radius = _leafRadius,
        shape = _MarkShape.leaf,
        opacity = 1;

  const _SkyMark.bat(this.x, this.y, double size)
      : radius = _batRadius * size,
        ink = SceneInk.bat,
        shape = _MarkShape.bat,
        opacity = 1,
        degrees = 0;

  const _SkyMark.confetto(this.x, this.y, this.ink, this.degrees)
      : radius = 4,
        shape = _MarkShape.confetto,
        opacity = 1;

  static const _leafRadius = 10.0;
  static const _batRadius = 15.0;

  final double x;
  final double y;
  final double radius;
  final SceneInk ink;
  final _MarkShape shape;
  final double opacity;
  final double degrees;

  /// Around the origin of [pen].
  void draw(_Pen pen) {
    switch (shape) {
      case _MarkShape.dot:
        pen.dots([(0, 0, radius)], ink, opacity);
      case _MarkShape.leaf:
        pen.canvas.rotate(degrees * math.pi / 180);
        pen.fill('M0 -7 C5 -5 6 2 0 7 C-6 2 -5 -5 0 -7 Z', ink);
        pen.line('M0 5 V10', ink, 1.4);
      case _MarkShape.confetto:
        pen.canvas.rotate(degrees * math.pi / 180);
        pen.box(-3, -1.5, 6, 3, ink, .8);
      case _MarkShape.bat:
        pen.canvas.scale(radius / _batRadius);
        pen.fill(
            'M0 2 C-3 -5 -10 -6 -15 -2 C-12 -2 -10 0 -9.5 3 C-7.5 .5 -5 .5 -3 3.5 L0 2.5 L3 3.5 '
            'C5 .5 7.5 .5 9.5 3 C10 0 12 -2 15 -2 C10 -6 3 -5 0 2 Z',
            ink);
        pen.canvas.drawOval(Rect.fromCenter(center: const Offset(0, 1), width: 6.4, height: 8.4),
            Paint()..color = pen.scene[ink]);
        pen.fill('M-2.6 -2 L-2.2 -5.5 L-.4 -2.8 Z M2.6 -2 L2.2 -5.5 L.4 -2.8 Z', ink);
    }
  }
}

/// Where the source has them, moved aside only where Home writes the date.
List<_SkyMark> _skyMarks(IslandScene scene) => switch (scene) {
      IslandScene.base ||
      IslandScene.christmasInSummer ||
      IslandScene.winter ||
      IslandScene.easter =>
        const [],
      IslandScene.christmas => _flakes,
      IslandScene.newYear || IslandScene.newYearInSummer => _stars,
      IslandScene.spring => _petals,
      IslandScene.autumn || IslandScene.easterInAutumn => _leaves,
      IslandScene.halloween => _bats,
      IslandScene.halloweenInSpring => const [..._petals, ..._bats],
      IslandScene.birthday => _confetti,
    };

/// At the places of the stars, already clear of the words.
const _confetti = [
  _SkyMark.confetto(30, 100, SceneInk.partyPink, 25), _SkyMark.confetto(92, 84, SceneInk.partyBlue, 70),
  _SkyMark.confetto(150, 100, SceneInk.partyYellow, -20),
  _SkyMark.confetto(338, 62, SceneInk.partyGreen, 40),
  _SkyMark.confetto(306, 112, SceneInk.partyPink, -35),
  _SkyMark.confetto(214, 84, SceneInk.partyGreen, 15), _SkyMark.confetto(96, 132, SceneInk.partyYellow, 55),
  _SkyMark.confetto(372, 96, SceneInk.partyBlue, -15), _SkyMark.confetto(20, 150, SceneInk.partyGreen, 80),
  _SkyMark.confetto(118, 212, SceneInk.partyPink, 10),
  _SkyMark.confetto(300, 226, SceneInk.partyYellow, -60),
];

const _flakes = [
  _SkyMark.flake(30, 110, 2.6), _SkyMark.flake(84, 92, 2), _SkyMark.flake(100, 128, 2.4),
  _SkyMark.flake(20, 190, 2.2), _SkyMark.flake(92, 196, 2), _SkyMark.flake(306, 66, 2.4),
  _SkyMark.flake(346, 96, 2), _SkyMark.flake(372, 62, 2.6), _SkyMark.flake(308, 214, 2.2),
  _SkyMark.flake(372, 204, 2.4), _SkyMark.flake(150, 98, 2), _SkyMark.flake(226, 86, 2.2),
  _SkyMark.flake(60, 92, 2), _SkyMark.flake(332, 130, 1.8), _SkyMark.flake(90, 226, 2),
  _SkyMark.flake(300, 240, 2),
];

const _stars = [
  _SkyMark.star(30, 100, 1.6), _SkyMark.star(92, 84, 1.2), _SkyMark.star(150, 100, 1.4),
  _SkyMark.star(338, 62, 1.6), _SkyMark.star(306, 112, 1.1), _SkyMark.star(214, 84, 1.2),
  _SkyMark.star(96, 132, 1), _SkyMark.star(372, 96, 1.3), _SkyMark.star(20, 150, 1.2),
  _SkyMark.star(118, 212, 1.2), _SkyMark.star(300, 226, 1.1),
];

const _petals = [
  _SkyMark(88, 214, 2.4, SceneInk.blossom), _SkyMark(322, 108, 2.2, SceneInk.blossom),
  _SkyMark(302, 232, 2.4, SceneInk.blossom), _SkyMark(86, 96, 2, SceneInk.blossom),
  _SkyMark(356, 136, 2, SceneInk.blossom), _SkyMark(86, 176, 1.8, SceneInk.blossom),
];

const _leaves = [
  _SkyMark.leaf(80, 158, SceneInk.orange, 30), _SkyMark.leaf(344, 100, SceneInk.hill, 20),
  _SkyMark.leaf(311, 186, SceneInk.yellow, 50), _SkyMark.leaf(40, 112, SceneInk.yellowDark, 15),
  _SkyMark.leaf(360, 134, SceneInk.orange, 40),
];

/// Outside the way of the sun, clear of the greeting.
const _bats = [
  _SkyMark.bat(34, 110, .9), _SkyMark.bat(364, 108, 1.15), _SkyMark.bat(17, 148, .8),
];

/// The cloud of the summer.
void _skyDecor(_Pen pen) {
  final scene = pen.scene.scene;
  if (scene != IslandScene.base && scene != IslandScene.christmasInSummer) return;
  pen.fill('M18 112h30a8 8 0 0 0 0 -16h-4a11 11 0 0 0 -21 3a7 7 0 0 0 -5 13z', SceneInk.cloud);
}

void _far(_Pen pen, Color? far) {
  switch (pen.scene.scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      pen.canvas.drawPath(svgPath('M150 0 C164 -9 196 -11 214 0 Z'),
          Paint()..color = far ?? pen.scene[SceneInk.far]);
    case IslandScene.spring || IslandScene.halloweenInSpring:
      pen.hollow(46, 44, 12, SceneInk.farther);
      pen.hollow(30, 34, 6, SceneInk.far);
    case IslandScene.autumn || IslandScene.easterInAutumn:
      pen.fill(_ridgePath, SceneInk.far);
      pen
        ..box(-20, -20, 150, 9, SceneInk.mist, 4.5)
        ..box(250, -28, 170, 9, SceneInk.mist, 4.5);
    case IslandScene.birthday:
      pen.hollow(46, 44, 12, SceneInk.farther);
      pen.hollow(28, 32, 6, SceneInk.far);
    case IslandScene.winter || IslandScene.christmas:
      pen.hollow(44, 48, 12, SceneInk.farther);
      pen.hollow(28, 30, 6, SceneInk.far);
    case IslandScene.newYear || IslandScene.newYearInSummer:
      pen.hollow(42, 46, 12, SceneInk.farther);
      pen.hollow(28, 30, 6, SceneInk.far);
      pen.dots(const [
        (22, -16, 1.5), (40, -22, 1.5), (64, -14, 1.5), (336, -20, 1.5), (360, -14, 1.5),
        (120, -6, 1.3), (262, -7, 1.3),
      ], SceneInk.light);
    case IslandScene.easter:
      pen.hollow(48, 40, 12, SceneInk.far);
      pen.hollow(26, 30, 5, SceneInk.farther);
    case IslandScene.halloween:
      pen.hollow(50, 46, 12, SceneInk.farther);
      pen.hollow(30, 28, 6, SceneInk.far);
  }
}

/// The hill behind the quokka, the same shape in every scene.
SceneInk _hillInk(IslandScene scene) => switch (scene) {
      IslandScene.autumn ||
      IslandScene.easterInAutumn ||
      IslandScene.winter ||
      IslandScene.christmas =>
        SceneInk.hillShade,
      _ => SceneInk.hill,
    };

void _left(_Pen pen) {
  final scene = pen.scene.scene;
  switch (scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      pen.fill(_hillPath, _hillInk(scene));
      pen.dots(_shrubs, SceneInk.hillShade);
    case IslandScene.spring || IslandScene.halloweenInSpring:
      // The cherry tree behind the hill.
      pen.line('M6 -40 V-70', SceneInk.trunk, 6);
      pen.dots(const [(4, -86, 26)], SceneInk.blossom);
      pen.dots(const [(-4, -98, 12)], SceneInk.blossomLight);
      pen.fill(_hillPath, _hillInk(scene));
      pen.dots(const [(84, -32, 7)], SceneInk.hillShade);
    case IslandScene.autumn || IslandScene.easterInAutumn:
      // The maples.
      pen.fill(_hillPath, _hillInk(scene));
      pen.dots(const [(12, -66, 24), (48, -62, 25), (30, -36, 24), (70, -40, 22)], SceneInk.hill);
      pen.fill('M0 -18 C40 -26 82 -16 102 0 H0 Z', SceneInk.soil);
    case IslandScene.winter || IslandScene.christmas:
      pen.fill(_hillPath, _hillInk(scene));
      pen
        ..fir(12, -4, 76, 46)
        ..fir(46, -2, 68, 46)
        ..fir(78, -2, 54, 40);
    case IslandScene.newYear || IslandScene.newYearInSummer:
      pen.fill(_hillPath, _hillInk(scene));
      if (scene == IslandScene.newYearInSummer) pen.dots(_shrubs, SceneInk.hillShade);
      pen.line('M86 -30 Q92 -50 90 -72', SceneInk.wire, 1.2);
      pen.lantern(90, -80, scale: .9);
    case IslandScene.easter:
      pen.fill(_hillPath, _hillInk(scene));
      pen
        ..flower(94, -16)
        ..flower(8, -66);
    case IslandScene.halloween:
      pen.fill(_hillPath, _hillInk(scene));
    case IslandScene.birthday:
      pen
        ..balloon(92, -74, 9, SceneInk.partyPink, 88, -34)
        ..balloon(106, -52, 7, SceneInk.partyYellow, 92, -22);
      pen.fill(_hillPath, _hillInk(scene));
  }
}

const _shrubs = [(10.0, -70.0, 12.0), (40.0, -78.0, 9.0), (84.0, -32.0, 7.0)];

void _right(_Pen pen) {
  final scene = pen.scene.scene;
  switch (scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      _lighthouseShore(pen);
      if (scene == IslandScene.christmasInSummer) {
        pen
          ..house(300, -8, 20, 14, SceneInk.white, roof: SceneInk.red)
          ..house(326, -20, 24, 16, SceneInk.white, roof: SceneInk.red);
      }
    case IslandScene.spring || IslandScene.halloweenInSpring:
      pen.fill('M288 0 C306 -30 342 -42 390 -38 V0 Z', SceneInk.hill);
      pen
        ..tree(322, -28, 10, 14, SceneInk.blossom, light: SceneInk.blossomLight)
        ..tree(372, -36, 12, 17, SceneInk.blossom, light: SceneInk.blossomLight);
      if (scene == IslandScene.halloweenInSpring) {
        pen
          ..pumpkin(311, -10, 6.5)
          ..pumpkin(346, -26, 8, face: true);
      } else {
        pen.dots(const [(304, -10, 2.2), (344, -30, 2.2), (352, -18, 2)], SceneInk.white);
      }
    case IslandScene.autumn || IslandScene.easterInAutumn:
      pen.fill('M288 0 C308 -20 344 -28 390 -24 V0 Z', SceneInk.soil);
      pen
        ..larch(308, -12, 40, 16, SceneInk.yellow)
        ..larch(325, -17, 46, 17, SceneInk.yellowDark)
        ..tree(350, -22, 8, 15, SceneInk.orange, light: SceneInk.yellow)
        ..larch(378, -22, 42, 17, SceneInk.yellow);
      if (scene == IslandScene.easterInAutumn) {
        pen
          ..egg(316, -7, SceneInk.egg4, SceneInk.white, 5, -10)
          ..egg(340, -11, SceneInk.egg3, SceneInk.egg5, 5, 12)
          ..egg(365, -12, SceneInk.egg2, SceneInk.white, 5, -8);
      }
    case IslandScene.winter:
      pen.fill('M288 0 C308 -26 344 -36 390 -30 V0 Z', SceneInk.snow);
      pen.line('M302 -8 C320 -22 348 -28 384 -24', SceneInk.snowShade, 3);
      pen
        ..fir(316, -17, 30, 22, trunk: true)
        ..fir(348, -27, 36, 26, trunk: true)
        ..fir(378, -28, 30, 22, trunk: true);
    case IslandScene.christmas:
      pen.fill('M286 0 C308 -22 344 -30 390 -26 V0 Z', SceneInk.snow);
      pen
        ..house(304, -8, 20, 15, SceneInk.wallBrown)
        ..house(329, -19, 25, 20, SceneInk.wallRed, chimney: SceneInk.wallBrown)
        ..house(359, -24, 21, 17, SceneInk.wallBlue)
        ..fir(386, -25, 30, 16, trunk: true);
    case IslandScene.newYear:
      pen.fill('M288 0 C306 -24 344 -34 390 -30 V0 Z', SceneInk.hill);
      pen.line('M306 -12 Q310 -22 309 -28 M330 -26 Q326 -40 326 -46 M374 -30 Q378 -44 376 -52',
          SceneInk.wire, 1.2);
      pen
        ..lantern(309, -35, scale: .8)
        ..lantern(326, -54)
        ..lantern(376, -60, scale: .9);
    case IslandScene.newYearInSummer:
      _lighthouseShore(pen);
      pen.line('M306 -11 Q310 -22 309 -28 M344 -26 Q340 -40 340 -46', SceneInk.wire, 1.2);
      pen
        ..lantern(309, -35, scale: .8)
        ..lantern(340, -54);
    case IslandScene.easter:
      pen.fill('M288 0 C306 -30 344 -42 390 -36 V0 Z', SceneInk.meadow);
      // A rabbit, far away.
      pen.at(324, -34, 1, 1, () {
        pen.canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 14, height: 12),
            Paint()..color = pen.scene[SceneInk.rabbit]);
        pen.dots(const [(6.5, -6, 4.2)], SceneInk.rabbit);
        pen.fill(
            'M5 -9 C3 -17 5 -20 7 -19 C9 -18 9 -13 8 -9 Z '
            'M8.5 -9 C8.5 -16 11 -19 12.5 -18 C14 -17 12 -12 10.5 -8 Z',
            SceneInk.rabbit);
        pen.dots(const [(-7, 1, 2.4)], SceneInk.white);
      });
      pen
        ..flower(346, -30)
        ..flower(372, -24)
        ..flower(304, -10)
        ..egg(360, -40, SceneInk.egg2, SceneInk.white, 5, 12);
    case IslandScene.halloween:
      pen.line(
          'M376 -30 C374 -44 378 -52 372 -64 M375 -46 C368 -50 364 -52 360 -60 '
          'M376 -40 C382 -44 386 -46 388 -54',
          SceneInk.branch,
          3.4);
      pen.fill('M288 0 C306 -30 344 -40 390 -34 V0 Z', SceneInk.farHill);
      pen
        ..pumpkin(308, -14, 7)
        ..pumpkin(338, -32, 8, face: true);
    case IslandScene.birthday:
      pen
        ..balloon(359, -64, 9, SceneInk.partyBlue, 370, -28)
        ..balloon(377, -72, 9, SceneInk.partyGreen, 372, -28);
      pen.fill('M288 0 C308 -22 344 -30 390 -26 V0 Z', SceneInk.hill);
      pen.cake(334, -20);
  }
}

void _lighthouseShore(_Pen pen) {
  pen.fill('M290 0 C310 -22 346 -32 390 -26 V0 Z', SceneInk.hill);
  pen.dots(const [(316, -15, 9), (338, -24, 8)], SceneInk.hillShade);
  pen.fill('M369 -24 L371 -54 H379 L381 -24 Z', SceneInk.white);
  pen.box(370.3, -44, 9.4, 6, SceneInk.red);
  pen.box(371.5, -61, 7, 7, SceneInk.lamp, 1);
  pen.fill('M370 -61 L375 -66 L380 -61 Z', SceneInk.red);
}

/// The line of the shore and what floats, or lies on the meadow, just below it.
void _band(_Pen pen) {
  final scene = pen.scene.scene;
  // A meadow has no shore.
  if (scene != IslandScene.easter) pen.box(0, -1, islandDesignWidth, 2, SceneInk.shore);
  switch (scene) {
    case IslandScene.base ||
          IslandScene.christmasInSummer ||
          IslandScene.autumn ||
          IslandScene.easterInAutumn:
      pen.line(_gleams, SceneInk.gleam, 3);
    case IslandScene.spring || IslandScene.halloweenInSpring:
      pen.line(_gleams, SceneInk.gleam, 3);
      pen.dots(const [(140, 10, 2.2), (232, 24, 2), (300, 12, 2.2), (178, 28, 1.8)],
          SceneInk.blossomLight);
    case IslandScene.birthday:
      pen.line(_gleams, SceneInk.gleam, 3);
      pen
        ..dots(const [(140, 10, 2.2), (300, 12, 2.2)], SceneInk.partyPink)
        ..dots(const [(232, 24, 2), (178, 28, 1.8)], SceneInk.partyYellow);
    case IslandScene.winter:
      pen
        ..box(112, 14, 56, 12, SceneInk.gleam, 6)
        ..box(193, 30, 44, 10, SceneInk.gleam, 5)
        ..box(247, 10, 40, 10, SceneInk.gleam, 5);
    case IslandScene.christmas:
      pen
        ..box(104, 14, 68, 12, SceneInk.gleam, 6)
        ..box(191, 28, 50, 10, SceneInk.gleam, 5);
    case IslandScene.newYear || IslandScene.newYearInSummer:
      for (final (x, y) in const [
        (128.0, 12.0), (172.0, 26.0), (214.0, 10.0), (252.0, 28.0), (286.0, 14.0),
      ]) {
        pen.lantern(x, y, scale: .72, glow: false);
        pen.at(x, y, 1, 1, () => pen.line('M-4 9h8M-2 14h4', SceneInk.light, 2, opacity: .7));
      }
    case IslandScene.easter:
      for (final (x, y) in const [
        (112.0, 20.0), (166.0, 34.0), (206.0, 18.0), (262.0, 30.0), (300.0, 16.0),
      ]) {
        pen.at(x, y, 1, 1, () => pen.line('M0 0 l3 -7 l2 6 l3 -8 l2 9', SceneInk.shore, 2));
      }
      pen
        ..egg(134, 16, SceneInk.egg1, SceneInk.white, 6.5, -14)
        ..egg(186, 24, SceneInk.egg3, SceneInk.egg5, 6.5, 10)
        ..egg(236, 14, SceneInk.egg4, SceneInk.white, 6.5, -8)
        ..egg(282, 24, SceneInk.egg2, SceneInk.egg3, 6.5, 16);
    case IslandScene.halloween:
      pen
        ..pumpkin(132, 18, 8)
        ..pumpkin(184, 28, 7, face: true)
        ..pumpkin(238, 16, 9)
        ..pumpkin(286, 28, 7);
  }
}

const _gleams = 'M112 18h50M192 30h30M250 16h34';

void _front(_Pen pen) {
  const sand = 'M0 -6 C26 -14 64 -11 100 3 V10 H0 Z';
  const lawn = 'M0 -6 C22 -15 66 -12 100 3 V10 H0 Z';
  final scene = pen.scene.scene;
  switch (scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      pen.fill(sand, SceneInk.front);
    case IslandScene.spring || IslandScene.halloweenInSpring:
      pen.fill(lawn, SceneInk.front);
      pen.dots(const [(20, -5, 3), (48, -8, 3), (76, -3, 3)], SceneInk.blossomLight);
      pen.dots(const [(34, -1, 2.6), (62, -6, 2.4), (8, -8, 2.4)], SceneInk.white);
      if (scene == IslandScene.halloweenInSpring) pen.pumpkin(102, -5, 8, face: true);
    case IslandScene.autumn || IslandScene.easterInAutumn:
      pen.fill('M0 -6 C20 -15 62 -12 100 3 V10 H0 Z', SceneInk.front);
      pen.dots(const [(18, -5, 3.4), (58, -7, 3.2)], SceneInk.yellow);
      pen.dots(const [(38, -8, 3.4), (80, -2, 3)], SceneInk.hill);
      if (scene == IslandScene.easterInAutumn) {
        pen.egg(100, -3, SceneInk.egg1, SceneInk.white, 6, 18);
      }
    case IslandScene.winter || IslandScene.christmas:
      pen.fill('M0 -7 C26 -16 62 -12 100 3 V10 H0 Z', SceneInk.snow);
      pen.line('M16 -3 C34 -8 58 -6 78 1', SceneInk.snowShade, 3);
    case IslandScene.newYear || IslandScene.newYearInSummer:
      pen.fill(sand, SceneInk.front);
      pen.lantern(100, -5, scale: .7, glow: false);
    case IslandScene.easter:
      pen.fill(lawn, SceneInk.front);
      pen
        ..egg(100, -3, SceneInk.egg5, SceneInk.white, 6, 18)
        ..flower(18, -6)
        ..flower(46, -8);
    case IslandScene.halloween:
      pen.fill('M0 -6 C22 -14 64 -11 100 3 V10 H0 Z', SceneInk.front);
      pen.pumpkin(102, -5, 8, face: true);
    case IslandScene.birthday:
      pen.fill(sand, SceneInk.front);
      pen.gift(100, 1);
      pen
        ..dots(const [(20, -5, 2.2), (62, -6, 2)], SceneInk.partyPink)
        ..dots(const [(42, -8, 2.2)], SceneInk.partyBlue);
  }
}

/// The edge of a sheet, a header or a band: a wave as wide as the screen, in
/// the colour of what is below it. Two shapes, to alternate.
class IslandWave extends StatelessWidget {
  const IslandWave({
    super.key,
    required this.color,
    this.height = 36,
    this.second = false,
    this.edge,
  });

  final Color color;
  final double height;
  final bool second;

  /// A line of this colour along the curve.
  final Color? edge;

  static const edgeWidth = 5.0;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size(double.infinity, height),
          painter: _WavePainter(color, second, edge: edge),
        ),
      );
}

class _WavePainter extends CustomPainter {
  const _WavePainter(this.color, this.second, {this.edge});

  final Color color;
  final bool second;
  final Color? edge;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / islandDesignWidth;
    // The curve is 30 high: a lower strip flattens it, it never runs over.
    final y = math.min(1.0, size.height / 30);
    final curve = second
        ? (Path()
          ..moveTo(0, 12 * y)
          ..cubicTo(70 * x, 30 * y, 130 * x, 0, 205 * x, 14 * y)
          ..cubicTo(280 * x, 28 * y, 330 * x, 30 * y, 390 * x, 10 * y))
        : (Path()
          ..moveTo(0, 18 * y)
          ..cubicTo(50 * x, 2 * y, 104 * x, 30 * y, 170 * x, 16 * y)
          ..cubicTo(236 * x, 2 * y, 300 * x, 0, 390 * x, 14 * y));
    // One more pixel below, or a hairline of the ground above shows through.
    final ground = Path.from(curve)
      ..lineTo(size.width, size.height + 1)
      ..lineTo(0, size.height + 1)
      ..close();
    canvas.drawPath(ground, Paint()..color = color);
    if (edge case final edge?) {
      canvas.drawPath(
        curve,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = IslandWave.edgeWidth
          // Past the two sides of the page, where a square end would show.
          ..strokeCap = StrokeCap.square
          ..color = edge,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.color != color || old.second != second || old.edge != edge;
}
