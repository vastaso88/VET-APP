import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../island/svg_path.dart';

/// A flat transform, composed as in an SVG `transform` attribute: each step works
/// in the space left by the ones before it.
@immutable
class AvatarMatrix {
  const AvatarMatrix(this.a, this.b, this.c, this.d, this.e, this.f);

  static const identity = AvatarMatrix(1, 0, 0, 1, 0, 0);

  static AvatarMatrix at(num x, num y) => AvatarMatrix(1, 0, 0, 1, x.toDouble(), y.toDouble());

  final double a, b, c, d, e, f;

  AvatarMatrix then(AvatarMatrix m) => AvatarMatrix(
        a * m.a + c * m.b,
        b * m.a + d * m.b,
        a * m.c + c * m.d,
        b * m.c + d * m.d,
        a * m.e + c * m.f + e,
        b * m.e + d * m.f + f,
      );

  AvatarMatrix move(num x, num y) => then(at(x, y));

  AvatarMatrix scale(num x, [num? y]) =>
      then(AvatarMatrix(x.toDouble(), 0, 0, (y ?? x).toDouble(), 0, 0));

  AvatarMatrix turn(num degrees) {
    final angle = degrees * math.pi / 180;
    final cos = math.cos(angle), sin = math.sin(angle);
    return then(AvatarMatrix(cos, sin, -sin, cos, 0, 0));
  }

  Float64List get storage => Float64List(16)
    ..[0] = a
    ..[1] = b
    ..[4] = c
    ..[5] = d
    ..[10] = 1
    ..[12] = e
    ..[13] = f
    ..[15] = 1;
}

/// An outline in SVG path data. The base of a piece of coat, its mask and its edge
/// share one, so they always move together.
class AvatarShape {
  AvatarShape(String this._d) : oval = null;

  AvatarShape.oval(num x, num y, num rx, [num? ry])
      : _d = null,
        oval = Rect.fromCenter(
          center: Offset(x.toDouble(), y.toDouble()),
          width: rx * 2.0,
          height: (ry ?? rx) * 2.0,
        );

  String? _d;
  Rect? oval;
  Path? _path;

  String? get d => _d;

  set d(String? value) {
    if (value == _d) return;
    _d = value;
    _path = null;
  }

  void setOval(Rect value) {
    oval = value;
    _path = null;
  }

  Path get path => _path ??= oval == null ? svgPathOnce(_d!) : (Path()..addOval(oval!));
}

/// One piece of the drawing: a group with a transform and a mask, that can draw a
/// shape of its own under its [children].
class AvatarNode {
  AvatarNode({
    this.at = AvatarMatrix.identity,
    this.clip,
    List<AvatarNode>? children,
  })  : children = children ?? [],
        shape = null,
        fill = null,
        stroke = null,
        width = 0,
        cap = StrokeCap.butt,
        join = StrokeJoin.miter;

  AvatarNode.shape(
    AvatarShape this.shape, {
    this.fill,
    this.stroke,
    this.width = 0,
    this.cap = StrokeCap.butt,
    this.join = StrokeJoin.miter,
    this.opacity = 1,
  })  : at = AvatarMatrix.identity,
        clip = null,
        children = const [];

  AvatarNode.path(String d, this.fill, {this.stroke, this.width = 0, this.opacity = 1})
      : at = AvatarMatrix.identity,
        clip = null,
        shape = AvatarShape(d),
        cap = StrokeCap.butt,
        join = StrokeJoin.miter,
        children = const [];

  /// A line with round ends.
  AvatarNode.line(String d, Color this.stroke, num width, {this.opacity = 1})
      : at = AvatarMatrix.identity,
        clip = null,
        shape = AvatarShape(d),
        width = width.toDouble(),
        fill = null,
        cap = StrokeCap.round,
        join = StrokeJoin.miter,
        children = const [];

  AvatarMatrix at;
  final AvatarShape? clip;
  final List<AvatarNode> children;
  final AvatarShape? shape;
  final Color? fill;
  final Color? stroke;
  final double width;
  final StrokeCap cap;
  final StrokeJoin join;

  /// Of this piece and of what it holds. The pieces of a faded group never overlap,
  /// so it is applied to each one instead of painting the group on a layer.
  double opacity = 1;

  bool visible = true;

  void paint(Canvas canvas, [double inherited = 1]) {
    final alpha = inherited * opacity;
    if (!visible || alpha <= 0) return;
    canvas.save();
    if (!identical(at, AvatarMatrix.identity)) canvas.transform(at.storage);
    if (clip case final clip?) canvas.clipPath(clip.path);
    if (shape case final shape?) {
      if (fill case final fill?) {
        canvas.drawPath(shape.path, Paint()..color = _faded(fill, alpha));
      }
      if (stroke case final stroke?) {
        canvas.drawPath(
          shape.path,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = _faded(stroke, alpha)
            ..strokeWidth = width
            ..strokeCap = cap
            ..strokeJoin = join,
        );
      }
    }
    for (final child in children) {
      child.paint(canvas, alpha);
    }
    canvas.restore();
  }

  /// Every filled shape again as a thick line of [color], to go under the drawing: what
  /// is left of it is a border all around. What is cut by a mask is inside already.
  void paintBorder(Canvas canvas, Color color, double width) {
    if (!visible || opacity <= 0 || clip != null) return;
    canvas.save();
    if (!identical(at, AvatarMatrix.identity)) canvas.transform(at.storage);
    if (shape != null && fill != null) {
      canvas.drawPath(
        shape!.path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color
          ..strokeWidth = width
          ..strokeJoin = StrokeJoin.round,
      );
    }
    for (final child in children) {
      child.paintBorder(canvas, color, width);
    }
    canvas.restore();
  }

  static Color _faded(Color color, double alpha) =>
      alpha >= 1 ? color : color.withValues(alpha: color.a * alpha);
}

/// A drawing and the part of its plane to show.
class AvatarDrawing {
  const AvatarDrawing(this.root, this.box, {this.stage});

  final AvatarNode root;
  final Rect box;

  /// Of a whole animal: null for a face.
  final AvatarStage? stage;

  /// The whole [box], as large as [size] allows, in its middle.
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width / box.width, size.height / box.height);
    canvas
      ..save()
      ..translate(
        (size.width - box.width * scale) / 2 - box.left * scale,
        (size.height - box.height * scale) / 2 - box.top * scale,
      )
      ..scale(scale);
    root.paint(canvas);
    canvas.restore();
  }

  /// The animal alone, about as wide as [size], with its feet on the lower edge. Ears, tail
  /// and leaps go beyond it. [border]: around it, where the ground is as dark as its coat.
  void paintStanding(Canvas canvas, Size size, {Color? border}) {
    final AvatarStage(:tracks, :body, :feet) = stage!;
    final scale = size.width / _standingWidth;
    tracks.visible = false;
    canvas
      ..save()
      ..translate(size.width / 2, size.height)
      ..scale(scale)
      ..translate(-feet.dx, -feet.dy);
    if (border != null) body.paintBorder(canvas, border, 5 / scale);
    root.paint(canvas);
    canvas.restore();
    tracks.visible = true;
  }

  static const _standingWidth = 390.0;
}

/// The parts of the drawing of a whole animal that a page can treat apart.
class AvatarStage {
  const AvatarStage({required this.tracks, required this.body, required this.feet});

  /// The ground that runs under a walking animal.
  final AvatarNode tracks;
  final AvatarNode body;

  /// The middle of the animal, on the floor.
  final Offset feet;
}
