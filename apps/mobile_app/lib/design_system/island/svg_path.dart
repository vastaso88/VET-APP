import 'dart:ui';

import 'package:path_parsing/path_parsing.dart';

final _parsed = <String, Path>{};

/// The [Path] of an SVG `d` attribute: the drawings of the island are written
/// as in the designer's source. Read once, then kept (the texts are constants).
Path svgPath(String d) => _parsed[d] ??= _read(d);

/// The same for a path worked out while painting, which is not worth keeping.
Path svgPathOnce(String d) => _read(d);

Path _read(String d) {
  final proxy = _PathProxy();
  writeSvgPathDataToPath(d, proxy);
  return proxy.path;
}

class _PathProxy extends PathProxy {
  final Path path = Path();

  @override
  void close() => path.close();

  @override
  void cubicTo(double x1, double y1, double x2, double y2, double x3, double y3) =>
      path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
}
