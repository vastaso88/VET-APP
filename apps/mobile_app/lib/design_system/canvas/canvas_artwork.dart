import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

/// Two-tone illustrations from the mobile Canvas atlas.
enum CanvasArt { pin, news, calendar, gallery, bag, plane, award, chat, med, scale, walk, ball, brush, bowl, marketBowl, condition, memoryPlant, guardianHeart }

class CanvasArtwork extends StatelessWidget {
  const CanvasArtwork(this.art, {super.key, this.size = 76});
  final CanvasArt art;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _Art(
        art, AppColors.primary, AppColors.secondary,
        // The small book cover needs a readable silhouette on dark paper.
        // Keep the original light illustration and use the existing stronger
        // sage only for this artwork in the dark palette.
        art == CanvasArt.condition && AppColors.isDark
            ? AppColors.secondary
            : AppColors.secondaryMid,
        AppColors.surface, AppColors.text,
      )),
    ),
  );
}

class _Art extends CustomPainter {
  const _Art(this.art, this.teal, this.sage, this.mid, this.paper, this.ink);
  final CanvasArt art;
  final Color teal, sage, mid, paper, ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    void rect(double x, double y, double w, double h, double r, Color c) =>
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h),Radius.circular(r)), Paint()..color=c);
    void circle(double x, double y, double r, Color c) =>
        canvas.drawCircle(Offset(x,y),r,Paint()..color=c);
    void path(Path p, Color c) => canvas.drawPath(p,Paint()..color=c);
    void line(Path p, Color c, double w) => canvas.drawPath(p, Paint()
      ..color=c..style=PaintingStyle.stroke..strokeWidth=w
      ..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round);
    switch (art) {
      case CanvasArt.guardianHeart:
        path(Path()..moveTo(50,91)..cubicTo(29,73,4,52,4,31)..cubicTo(4,8,31,2,50,24)..cubicTo(69,2,96,8,96,31)..cubicTo(96,52,71,73,50,91)..close(),teal);
        line(Path()..moveTo(18,49)..lineTo(39,49)..lineTo(45,34)..lineTo(55,63)..lineTo(62,49)..lineTo(82,49),paper,4);
      case CanvasArt.pin:
        path(Path()..moveTo(50,93)..quadraticBezierTo(9,55,17,31)
          ..quadraticBezierTo(21,9,50,8)..quadraticBezierTo(79,9,83,35)
          ..quadraticBezierTo(86,57,50,93)..close(),teal);
        circle(50,40,19,paper);circle(50,40,10,sage);
      case CanvasArt.news:
        rect(16,11,68,76,6,teal);rect(10,7,66,74,6,paper);
        rect(16,14,54,14,3,teal);rect(17,34,23,23,3,sage);
        for(final y in [37.0,46.0,55.0]) {line(Path()..moveTo(47,y)..lineTo(68,y),ink,4);}
        line(Path()..moveTo(17,64)..lineTo(68,64)..moveTo(17,72)..lineTo(60,72),teal,4);
      case CanvasArt.calendar:
        rect(10,16,80,71,14,mid);rect(10,16,80,24,10,teal);
        line(Path()..moveTo(31,10)..lineTo(31,27)..moveTo(69,10)..lineTo(69,27),ink,7);
        line(Path()..moveTo(32,59)..lineTo(44,70)..lineTo(67,49),teal,7);
      case CanvasArt.gallery:
        canvas.save();canvas.translate(50,50);canvas.rotate(0.17);canvas.translate(-50,-50);
        rect(17,7,69,85,5,teal);canvas.restore();
        canvas.save();canvas.translate(50,50);canvas.rotate(-0.12);canvas.translate(-50,-50);
        rect(11,10,69,80,6,paper);rect(17,16,57,57,3,mid);circle(57,31,9,paper);
        path(Path()..moveTo(17,53)..lineTo(33,33)..lineTo(61,73)..lineTo(17,73)..close(),sage);
        path(Path()..moveTo(24,73)..lineTo(56,45)..lineTo(74,63)..lineTo(74,73)..close(),teal);
        canvas.restore();
      case CanvasArt.bag:
        line(Path()..moveTo(31,36)..cubicTo(31,4,69,4,69,36),teal,7);
        rect(7,31,86,57,13,teal);rect(7,31,86,26,10,sage);rect(43,49,14,15,5,paper);
      case CanvasArt.plane:
        circle(49,48,38,mid);
        path(Path()..moveTo(7,46)..lineTo(90,14)..lineTo(62,90)..lineTo(44,59)..lineTo(82,22)..lineTo(35,52)..close(),teal);
        path(Path()..moveTo(35,52)..lineTo(82,22)..lineTo(44,59)..lineTo(35,80)..close(),ink);
      case CanvasArt.award:
        path(Path()..moveTo(30,52)..lineTo(16,92)..lineTo(39,85)..lineTo(47,98)..lineTo(57,60)..moveTo(64,49)..lineTo(85,90)..lineTo(64,85)..lineTo(55,96)..lineTo(47,55)..close(),teal);
        circle(50,39,33,sage);circle(50,39,26,mid);
        path(Path()..moveTo(50,18)..lineTo(56,32)..lineTo(72,32)..lineTo(60,43)..lineTo(64,59)..lineTo(50,50)..lineTo(36,59)..lineTo(40,43)..lineTo(28,32)..lineTo(44,32)..close(),teal);
      case CanvasArt.memoryPlant:
        line(Path()..moveTo(50,65)..quadraticBezierTo(50,40,44,28),teal,4);
        path(Path()..moveTo(46,45)..cubicTo(25,49,12,30,13,13)
          ..cubicTo(36,8,51,24,46,45)..close(),sage);
        path(Path()..moveTo(50,42)..cubicTo(52,16,75,8,89,13)
          ..cubicTo(89,35,69,51,50,42)..close(),mid);
        path(Path()..moveTo(30,60)..lineTo(71,60)..lineTo(65,91)
          ..lineTo(36,91)..close(),teal);
        rect(27,58,47,8,3,ink);
      case CanvasArt.condition:
        canvas.save();canvas.translate(50,50);canvas.rotate(-0.15);canvas.translate(-50,-50);
        rect(15,9,69,82,8,teal);rect(21,8,64,76,6,paper);rect(27,12,56,66,5,mid);
        path(Path()..moveTo(55,63)..cubicTo(48,55,33,45,38,34)
          ..cubicTo(41,26,51,27,55,35)..cubicTo(59,27,69,26,72,34)
          ..cubicTo(77,45,62,55,55,63)..close(),paper);
        line(Path()..moveTo(29,84)..lineTo(75,84),sage,4);
        canvas.restore();
      case CanvasArt.med:
        line(Path()..moveTo(33,26)..lineTo(33,15)..lineTo(67,15)..lineTo(67,26),ink,7);
        rect(7,25,86,63,13,teal);
        line(Path()..moveTo(34,56)..lineTo(66,56)..moveTo(50,40)..lineTo(50,72),paper,11);
      case CanvasArt.scale:
        rect(10,12,80,76,21,teal);rect(16,16,68,64,16,sage);
        path(Path()..moveTo(26,29)..quadraticBezierTo(50,11,74,29)..lineTo(64,47)..quadraticBezierTo(49,40,36,47)..close(),paper);
        line(Path()..moveTo(50,43)..lineTo(58,27),ink,4);circle(50,43,4,ink);
        line(Path()..moveTo(30,59)..lineTo(30,69)..moveTo(70,59)..lineTo(70,69),mid,7);
      case CanvasArt.walk:
        line(Path()..moveTo(56,75)..cubicTo(59,107,3,83,16,56)..cubicTo(26,38,61,82,76,51),sage,6);
        canvas.save();canvas.translate(67,35);canvas.rotate(0.42);canvas.translate(-67,-35);
        rect(49,4,37,55,17,teal);rect(58,12,19,30,9,paper);
        line(Path()..moveTo(68,58)..lineTo(68,70),teal,6);canvas.restore();
        circle(54,73,9,teal);circle(54,73,4,paper);
      case CanvasArt.ball:
        circle(43,51,33,teal);
        line(Path()..moveTo(23,25)..quadraticBezierTo(61,48,66,74)..moveTo(12,43)..quadraticBezierTo(38,22,62,26)..moveTo(12,60)..quadraticBezierTo(42,36,73,42)..moveTo(22,75)..quadraticBezierTo(45,57,75,56),mid,5);
        line(Path()..moveTo(52,83)..cubicTo(76,89,65,67,81,72)..quadraticBezierTo(95,78,93,68),ink,4);
      case CanvasArt.brush:
        canvas.save();canvas.translate(50,50);canvas.rotate(0.56);canvas.translate(-50,-50);
        rect(40,39,18,59,9,teal);rect(24,7,52,58,18,teal);rect(29,12,42,45,13,mid);
        for(final x in [37.0,50.0,63.0]) {for(final y in [23.0,34.0,45.0]) {circle(x,y,3,teal);}}
        canvas.restore();
      case CanvasArt.bowl:
        path(Path()..moveTo(13,40)..lineTo(24,78)..quadraticBezierTo(50,91,76,78)..lineTo(87,40)..close(),teal);
        canvas.drawOval(Rect.fromLTWH(13,24,74,32),Paint()..color=sage);
        canvas.drawOval(Rect.fromLTWH(22,31,56,18),Paint()..color=paper);
        for (final (x,y) in [(39.0,41.0),(52.0,38.0),(63.0,42.0)]) {circle(x,y,5,mid);}
        rect(41,63,18,8,4,mid);
      case CanvasArt.marketBowl:
        // Marketplace category symbol: illustrative, never a seller photo.
        // Broad silhouette and a small heart echo the original Canvas motif.
        path(Path()..moveTo(18,42)..quadraticBezierTo(18,25,32,28)
          ..quadraticBezierTo(36,12,50,21)..quadraticBezierTo(60,12,69,28)
          ..quadraticBezierTo(82,25,84,42)..close(),mid);
        path(Path()..moveTo(10,42)..quadraticBezierTo(10,38,16,38)
          ..lineTo(84,38)..quadraticBezierTo(90,38,90,42)
          ..lineTo(80,76)..quadraticBezierTo(77,84,68,84)
          ..lineTo(32,84)..quadraticBezierTo(23,84,20,76)..close(),teal);
        path(Path()..moveTo(50,72)..cubicTo(44,68,32,60,37,53)
          ..cubicTo(40,47,47,50,50,55)..cubicTo(53,50,60,47,63,53)
          ..cubicTo(68,60,56,68,50,72)..close(),paper);
      case CanvasArt.chat:
        rect(6,16,88,59,18,teal);
        path(Path()..moveTo(17,66)..lineTo(17,92)..lineTo(43,71)..close(),teal);
        for(final x in [30.0,50.0,70.0]) {circle(x,46,5,paper);}
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Art oldDelegate) => art!=oldDelegate.art || teal!=oldDelegate.teal ||
    sage!=oldDelegate.sage || mid!=oldDelegate.mid || paper!=oldDelegate.paper || ink!=oldDelegate.ink;
}
