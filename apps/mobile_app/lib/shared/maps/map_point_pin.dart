import 'package:flutter/material.dart';

/// Visual symbol only; the parent Marker retains its actual coordinate and
/// a 44 logical pixel tap region. Place the bottom centre on that coordinate.
class MapPointPin extends StatelessWidget {
  const MapPointPin({
    super.key,
    required this.fill,
    required this.outline,
    required this.ink,
    required this.icon,
  });

  final Color fill;
  final Color outline;
  final Color ink;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(width: 30, height: 36, child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _PinPainter(fill, outline))),
      Positioned(top: 5, left: 0, right: 0, child: Icon(icon, size: 16, color: ink)),
    ])),
  );
}

class _PinPainter extends CustomPainter {
  const _PinPainter(this.fill, this.outline);
  final Color fill;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height - 1)
      ..cubicTo(12, 31, 1, 23, 1, 14)
      ..cubicTo(1, 6, 7, 1, 15, 1)
      ..cubicTo(23, 1, 29, 6, 29, 14)
      ..cubicTo(29, 23, 18, 31, 15, size.height - 1)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(path, Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.outline != outline;
}
