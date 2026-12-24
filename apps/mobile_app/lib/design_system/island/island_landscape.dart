import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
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
/// or the size changes) that says nothing to a screen reader.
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

  /// Clouds, snow and stars, as on Home.
  final bool decorated;

  /// Where something is written on the landscape: no flake and no star falls
  /// there, for they would look like stains on the letters.
  final List<Rect> words;

  /// The flakes, or the stars, that [decorated] draws on a landscape [width] wide.
  @visibleForTesting
  static List<Rect> specks(
    IslandScene scene, {
    required double width,
    required double horizon,
    double shoreScale = 1,
    List<Rect> words = const [],
  }) {
    final wide = width / islandDesignWidth;
    return [
      for (final (x, y, radius) in _specks[scene] ?? const <(double, double, double)>[])
        Rect.fromCircle(
          center: Offset(x * wide, horizon + (y - 262) * shoreScale),
          radius: radius * shoreScale,
        ),
    ].where((speck) => !words.any(speck.inflate(3).overlaps)).toList();
  }

  final bool leftShore;

  /// In place of the scene's sky (the petrol of the opening page).
  final Color? sky;

  /// In place of the far island of the neutral scene, when [sky] is dark.
  final Color? far;

  /// The scene in use when null.
  final ScenePalette? scene;

  final IslandLayers layers;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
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
  const _LandscapePainter({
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
  });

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
      final speck = Paint()
        ..color = scene.scene == IslandScene.newYear
            ? scene[SceneInk.star].withValues(alpha: .85)
            : scene[SceneInk.flake].withValues(alpha: .95);
      for (final at in IslandLandscape.specks(scene.scene,
          width: size.width, horizon: horizon, shoreScale: shoreScale, words: words)) {
        canvas.drawOval(at, speck);
      }
    }
    pen.at(0, horizon, wide, shoreScale, () => _far(pen, far));
    if (dayArc case final arc?) {
      final centre = Offset(size.width / 2, horizon);
      _arc(canvas, arc, centre);
      paintIslandSun(canvas, scene, centre + arc.point(arc.at), sunRadius);
    }
    if (sun case final sun?) paintIslandSun(canvas, scene, Offset(sun.dx * wide, sun.dy), sunRadius);
  }

  void _paintShores(Canvas canvas, Size size, _Pen pen, double wide) {
    canvas.drawRect(
      Rect.fromLTRB(0, horizon, size.width, size.height),
      Paint()..color = scene[SceneInk.water],
    );
    pen.at(0, horizon, wide, 1, () => _band(pen));
    if (leftShore) pen.at(0, horizon, shoreScale, shoreScale, () => _left(pen));
    pen.at(size.width - islandDesignWidth * shoreScale, horizon, shoreScale, shoreScale,
        () => _right(pen));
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
          ..moveTo(0, -left)
          ..cubicTo(56, -(left + 14), 120, -(middle + 4), 195, -middle)
          ..cubicTo(270, -(middle - 4), 330, -(right + 16), 390, -right)
          ..lineTo(390, 0)
          ..lineTo(0, 0)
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

  void lantern(double x, double y, {double scale = 1, bool glow = true}) => at(x, y, scale, scale, () {
        if (glow) dots(const [(0, 0, 12)], SceneInk.light, .22);
        box(-5, -7, 10, 14, SceneInk.lightOrange, 4);
        box(-2.5, -4, 5, 8, SceneInk.light, 2.5);
      });
}

const _hillPath = 'M0 -74 C30 -84 86 -76 100 0 H0 Z';

/// Flakes and stars: x, y (the horizon is at 262) and radius.
const _specks = <IslandScene, List<(double, double, double)>>{
  IslandScene.christmas: [
        (30, 110, 2.6), (84, 92, 2), (100, 128, 2.4), (20, 190, 2.2), (92, 196, 2),
        (306, 66, 2.4), (346, 96, 2), (372, 62, 2.6), (308, 214, 2.2), (372, 204, 2.4),
        (150, 98, 2), (226, 86, 2.2), (60, 92, 2), (332, 130, 1.8), (90, 226, 2), (300, 240, 2),
  ],
  IslandScene.newYear: [
        (30, 100, 1.6), (92, 84, 1.2), (150, 100, 1.4), (338, 62, 1.6), (306, 112, 1.1),
        (214, 84, 1.2), (96, 132, 1), (372, 96, 1.3), (20, 150, 1.2), (118, 212, 1.2),
        (300, 226, 1.1),
  ],
};

void _skyDecor(_Pen pen) {
  switch (pen.scene.scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      pen.fill('M18 112h30a8 8 0 0 0 0 -16h-4a11 11 0 0 0 -21 3a7 7 0 0 0 -5 13z', SceneInk.cloud);
    case IslandScene.winter || IslandScene.christmas || IslandScene.newYear:
      break;
  }
}

void _far(_Pen pen, Color? far) {
  switch (pen.scene.scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      pen.canvas.drawPath(svgPath('M150 0 C164 -9 196 -11 214 0 Z'),
          Paint()..color = far ?? pen.scene[SceneInk.far]);
    case IslandScene.winter || IslandScene.christmas:
      pen.hollow(44, 48, 12, SceneInk.farther);
      pen.hollow(28, 30, 6, SceneInk.far);
    case IslandScene.newYear:
      pen.hollow(42, 46, 12, SceneInk.farther);
      pen.hollow(28, 30, 6, SceneInk.far);
      pen.dots(const [
        (22, -16, 1.5), (40, -22, 1.5), (64, -14, 1.5), (336, -20, 1.5), (360, -14, 1.5),
        (120, -6, 1.3), (262, -7, 1.3),
      ], SceneInk.light);
  }
}

void _left(_Pen pen) {
  switch (pen.scene.scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      pen.fill(_hillPath, SceneInk.hill);
      pen.dots(const [(10, -70, 12), (40, -78, 9), (84, -32, 7)], SceneInk.hillShade);
    case IslandScene.winter || IslandScene.christmas:
      pen.fill(_hillPath, SceneInk.hillShade);
      pen
        ..fir(12, -4, 76, 46)
        ..fir(46, -2, 68, 46)
        ..fir(78, -2, 54, 40);
    case IslandScene.newYear:
      pen.fill(_hillPath, SceneInk.hill);
      pen.line('M86 -30 Q92 -50 90 -72', SceneInk.wire, 1.2);
      pen.lantern(90, -80, scale: .9);
  }
}

void _right(_Pen pen) {
  final scene = pen.scene.scene;
  switch (scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      pen.fill('M290 0 C310 -22 346 -32 390 -26 V0 Z', SceneInk.hill);
      pen.dots(const [(316, -15, 9), (338, -24, 8)], SceneInk.hillShade);
      // The lighthouse.
      pen.fill('M369 -24 L371 -54 H379 L381 -24 Z', SceneInk.white);
      pen.box(370.3, -44, 9.4, 6, SceneInk.red);
      pen.box(371.5, -61, 7, 7, SceneInk.lamp, 1);
      pen.fill('M370 -61 L375 -66 L380 -61 Z', SceneInk.red);
      if (scene == IslandScene.christmasInSummer) {
        pen
          ..house(300, -8, 20, 14, SceneInk.white, roof: SceneInk.red)
          ..house(326, -20, 24, 16, SceneInk.white, roof: SceneInk.red);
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
  }
}

/// The line of the shore and what floats just below it.
void _band(_Pen pen) {
  pen.box(0, -1, islandDesignWidth, 2, SceneInk.shore);
  switch (pen.scene.scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      pen.line('M112 18h50M192 30h30M250 16h34', SceneInk.gleam, 3);
    case IslandScene.winter:
      pen
        ..box(112, 14, 56, 12, SceneInk.gleam, 6)
        ..box(193, 30, 44, 10, SceneInk.gleam, 5)
        ..box(247, 10, 40, 10, SceneInk.gleam, 5);
    case IslandScene.christmas:
      pen
        ..box(104, 14, 68, 12, SceneInk.gleam, 6)
        ..box(191, 28, 50, 10, SceneInk.gleam, 5);
    case IslandScene.newYear:
      for (final (x, y) in const [(128.0, 12.0), (172.0, 26.0), (214.0, 10.0), (252.0, 28.0), (286.0, 14.0)]) {
        pen.lantern(x, y, scale: .72, glow: false);
        pen.at(x, y, 1, 1, () => pen.line('M-4 9h8M-2 14h4', SceneInk.light, 2, opacity: .7));
      }
  }
}

void _front(_Pen pen) {
  switch (pen.scene.scene) {
    case IslandScene.base || IslandScene.christmasInSummer:
      pen.fill('M0 -6 C26 -14 64 -11 100 3 V10 H0 Z', SceneInk.front);
    case IslandScene.winter || IslandScene.christmas:
      pen.fill('M0 -7 C26 -16 62 -12 100 3 V10 H0 Z', SceneInk.snow);
      pen.line('M16 -3 C34 -8 58 -6 78 1', SceneInk.snowShade, 3);
    case IslandScene.newYear:
      pen.fill('M0 -6 C26 -14 64 -11 100 3 V10 H0 Z', SceneInk.front);
      pen.lantern(100, -5, scale: .7, glow: false);
  }
}

/// The edge of a sheet, a header or a band: a wave as wide as the screen, in
/// the colour of what is below it. Two shapes, to alternate.
class IslandWave extends StatelessWidget {
  const IslandWave({super.key, required this.color, this.height = 36, this.second = false});

  final Color color;
  final double height;
  final bool second;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size(double.infinity, height),
          painter: _WavePainter(color, second),
        ),
      );
}

class _WavePainter extends CustomPainter {
  const _WavePainter(this.color, this.second);

  final Color color;
  final bool second;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / islandDesignWidth;
    // The curve is 30 high: a lower strip flattens it, it never runs over.
    final y = math.min(1.0, size.height / 30);
    final path = second
        ? (Path()
          ..moveTo(0, 12 * y)
          ..cubicTo(70 * x, 30 * y, 130 * x, 0, 205 * x, 14 * y)
          ..cubicTo(280 * x, 28 * y, 330 * x, 30 * y, 390 * x, 10 * y))
        : (Path()
          ..moveTo(0, 18 * y)
          ..cubicTo(50 * x, 2 * y, 104 * x, 30 * y, 170 * x, 16 * y)
          ..cubicTo(236 * x, 2 * y, 300 * x, 0, 390 * x, 14 * y));
    // One more pixel below, or a hairline of the ground above shows through.
    path
      ..lineTo(size.width, size.height + 1)
      ..lineTo(0, size.height + 1)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color || old.second != second;
}
