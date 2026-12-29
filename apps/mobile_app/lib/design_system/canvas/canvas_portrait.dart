import 'package:flutter/material.dart';
import '../atoms/animal_figure.dart';
import '../tokens/app_colors.dart';

/// Original atlas portraits, rendered as vector paths at any density.
class CanvasPortrait extends StatelessWidget {
  const CanvasPortrait({super.key, required this.figure, required this.size,this.portraitTone});
  final AnimalFigure figure;
  final double size;
  final Color? portraitTone;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension:size,
    child:CustomPaint(painter:_Portrait(figure, portraitTone ?? AppColors.primary,
      AppColors.secondary, AppColors.secondaryMid, AppColors.surface, AppColors.text)),
  );
}

class _Portrait extends CustomPainter {
  const _Portrait(this.figure,this.teal,this.sage,this.mid,this.paper,this.ink);
  final AnimalFigure figure;
  final Color teal,sage,mid,paper,ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width/100,size.height/100);
    void path(Path p, Color c) => canvas.drawPath(p,Paint()..color=c);
    void line(Path p, Color c, double w) => canvas.drawPath(p,Paint()..color=c
      ..style=PaintingStyle.stroke..strokeWidth=w..strokeCap=StrokeCap.round);
    void dot(double x,double y,double r,Color c) => canvas.drawCircle(Offset(x,y),r,Paint()..color=c);
    if(figure==AnimalFigure.dog) {
      path(Path()..moveTo(21,35)..quadraticBezierTo(16,14,34,15)..quadraticBezierTo(52,19,74,14)..quadraticBezierTo(89,15,82,44)..lineTo(85,60)..cubicTo(86,95,18,95,17,61)..close(),sage);
      path(Path()..moveTo(32,17)..cubicTo(15,7,-4,48,9,60)..quadraticBezierTo(23,70,32,17)..moveTo(70,16)..cubicTo(88,7,104,48,92,59)..quadraticBezierTo(77,68,70,16)..close(),teal);
      path(Path()..moveTo(54,19)..cubicTo(45,42,46,46,34,56)..quadraticBezierTo(13,78,49,85)..quadraticBezierTo(88,83,65,54)..lineTo(60,18)..close(),paper);
    } else if(figure==AnimalFigure.rabbit) {
      path(Path()..moveTo(26,50)..cubicTo(-8,-8,30,-10,44,43)..lineTo(55,43)..cubicTo(64,-13,100,0,76,48)..cubicTo(113,103,-13,103,26,50)..close(),mid);
      path(Path()..moveTo(30,34)..quadraticBezierTo(8,1,23,14)..lineTo(39,37)..moveTo(62,36)..quadraticBezierTo(82,-1,77,19)..lineTo(72,37)..close(),sage);
    } else {
      path(Path()..moveTo(13,46)..lineTo(14,10)..quadraticBezierTo(15,6,20,10)..lineTo(37,24)..quadraticBezierTo(51,19,64,24)..lineTo(84,10)..quadraticBezierTo(89,6,89,13)..lineTo(88,47)..quadraticBezierTo(102,85,51,86)..quadraticBezierTo(-2,85,13,46)..close(),teal);
      path(Path()..moveTo(50,32)..quadraticBezierTo(55,54,68,61)..cubicTo(88,77,56,91,37,83)..quadraticBezierTo(14,74,32,61)..quadraticBezierTo(47,54,50,32)..close(),paper);
      path(Path()..moveTo(20,19)..lineTo(31,27)..lineTo(20,32)..close()..moveTo(82,19)..lineTo(82,32)..lineTo(72,27)..close(),sage);
      line(Path()..moveTo(23,60)..lineTo(4,56)..moveTo(23,65)..lineTo(6,68)..moveTo(77,60)..lineTo(96,56)..moveTo(77,65)..lineTo(94,68),ink,2);
    }
    final y=figure==AnimalFigure.rabbit?58.0:49.0;
    dot(33,y,5,mid);dot(68,y,5,mid);
    dot(34,y,2.7,ink);dot(67,y,2.7,ink);
    path(Path()..moveTo(44,60)..quadraticBezierTo(51,57,57,60)..quadraticBezierTo(55,67,50,67)..quadraticBezierTo(45,67,44,60)..close(),ink);
    line(Path()..moveTo(50,67)..quadraticBezierTo(46,73,42,69)..moveTo(50,67)..quadraticBezierTo(54,73,58,69),ink,1.9);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Portrait oldDelegate) => figure!=oldDelegate.figure || teal!=oldDelegate.teal ||
    sage!=oldDelegate.sage || mid!=oldDelegate.mid || paper!=oldDelegate.paper || ink!=oldDelegate.ink;
}
