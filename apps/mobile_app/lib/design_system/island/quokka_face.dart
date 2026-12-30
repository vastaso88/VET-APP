import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import 'svg_path.dart';

/// The faces of the quokka: the same head, other eyes, brows and mouth.
enum QuokkaMood { smile, happy, curious, thinking, reassuring, surprised, attentive }

/// What the quokka wears on a holiday, laid over the head, never part of it.
enum QuokkaHat {
  santa,
  party,
  daisy,
  witch;

  /// Whether it stands well above the head, that then needs room over it.
  bool get isTall => this == party || this == witch;

  /// The hat of a scene; none on ordinary days.
  static QuokkaHat? of(IslandScene scene) => switch (scene) {
        IslandScene.christmas || IslandScene.christmasInSummer => santa,
        IslandScene.newYear || IslandScene.newYearInSummer || IslandScene.birthday => party,
        IslandScene.easter || IslandScene.easterInAutumn => daisy,
        IslandScene.halloween || IslandScene.halloweenInSpring => witch,
        IslandScene.base ||
        IslandScene.spring ||
        IslandScene.autumn ||
        IslandScene.winter =>
          null,
      };
}

/// The quokka's head, drawn from the official shapes. Its two colours never
/// change: paper head, petrol marks, in every theme and season. It always sits
/// on sea, sky, a hill or petrol, never on the yellow of the sun.
class QuokkaFace extends StatelessWidget {
  const QuokkaFace({super.key, this.mood = QuokkaMood.smile, this.hat, required this.width});

  final QuokkaMood mood;
  final QuokkaHat? hat;
  final double width;

  static double heightFor(double width) => width * _boxHeight / _boxWidth;
  static double widthFor(double height) => height * _boxWidth / _boxHeight;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size(width, heightFor(width)),
          painter: _QuokkaPainter(mood, hat),
        ),
      );
}

/// Only the holiday's hat, to lay over a head that is already an image (the
/// logo): [width] is the width of that head.
class QuokkaHatOverlay extends StatelessWidget {
  const QuokkaHatOverlay({super.key, required this.hat, required this.width});

  final QuokkaHat hat;
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size(width, QuokkaFace.heightFor(width)),
          painter: _HatPainter(hat),
        ),
      );
}

const _boxLeft = 150.0, _boxTop = 60.0, _boxWidth = 954.0, _boxHeight = 880.0;

class _QuokkaPainter extends CustomPainter {
  const _QuokkaPainter(this.mood, this.hat);

  final QuokkaMood mood;
  final QuokkaHat? hat;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _boxWidth);
    canvas.translate(-_boxLeft, -_boxTop);
    if (mood == QuokkaMood.curious) {
      canvas.translate(627, 600);
      canvas.rotate(-9 * 3.141592653589793 / 180);
      canvas.translate(-627, -600);
    }
    for (final piece in _moods[mood]!) {
      final paint = Paint()
        ..isAntiAlias = true
        ..color = piece.paper ? AppColors.brandPaper : AppColors.brandDeep;
      if (piece.stroke > 0) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = piece.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
      }
      canvas.save();
      canvas.translate(piece.dx, piece.dy);
      canvas.scale(piece.scale);
      canvas.drawPath(svgPath(piece.path), paint);
      canvas.restore();
    }
    canvas.restore();
    if (hat case final hat?) _paintHat(canvas, size.width, hat);
  }

  @override
  bool shouldRepaint(_QuokkaPainter old) => old.mood != mood || old.hat != hat;
}

class _HatPainter extends CustomPainter {
  const _HatPainter(this.hat);

  final QuokkaHat hat;

  @override
  void paint(Canvas canvas, Size size) => _paintHat(canvas, size.width, hat);

  @override
  bool shouldRepaint(_HatPainter old) => old.hat != hat;
}

/// Where a hat sits, as fractions of the head's width, and how it is turned.
void _paintHat(Canvas canvas, double head, QuokkaHat hat) {
  final (left, top, side, degrees) = switch (hat) {
    QuokkaHat.santa => (0.44, -0.17, 0.56, 14.0),
    QuokkaHat.party => (0.50, -0.24, 0.44, 16.0),
    QuokkaHat.daisy => (0.66, -0.04, 0.30, 0.0),
    QuokkaHat.witch => (0.46, -0.24, 0.52, 14.0),
  };
  canvas.save();
  canvas.translate((left + side / 2) * head, (top + side / 2) * head);
  canvas.rotate(degrees * 3.141592653589793 / 180);
  canvas.scale(side * head / 100);
  canvas.translate(-50, -50);
  void fill(String path, Color color) =>
      canvas.drawPath(svgPath(path), Paint()..color = color);
  void dot(double x, double y, double r) =>
      canvas.drawCircle(Offset(x, y), r, Paint()..color = AppSceneColors.hatWhite);
  switch (hat) {
    case QuokkaHat.santa:
      fill('M14 70 C18 36 46 14 74 22 C88 26 96 40 94 58 C86 44 74 40 62 44 C70 52 74 62 74 72 Z',
          AppSceneColors.hatRed);
      fill('M8 74 C24 60 58 58 80 70 C84 76 82 84 76 86 C56 78 30 80 14 88 C6 86 4 80 8 74 Z',
          AppSceneColors.hatWhite);
      dot(92, 62, 10);
    case QuokkaHat.party:
      fill('M20 84 L52 8 L84 84 Z', AppSceneColors.hatGold);
      fill('M33 53 L71 53 L77 68 L27 68 Z M44 27 L60 27 L65 40 L39 40 Z', AppSceneColors.hatCoral);
      dot(52, 8, 8);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(14, 80, 76, 10), const Radius.circular(5)),
        Paint()..color = AppSceneColors.hatWhite,
      );
    case QuokkaHat.daisy:
      final petal = Rect.fromCenter(center: const Offset(0, -26), width: 22, height: 34);
      canvas.save();
      canvas.translate(50, 50);
      for (var i = 0; i < 8; i++) {
        canvas.drawOval(petal, Paint()..color = AppSceneColors.hatWhite);
        canvas.rotate(math.pi / 4);
      }
      canvas.restore();
      canvas.drawCircle(const Offset(50, 50), 13, Paint()..color = AppSceneColors.hatYellow);
    case QuokkaHat.witch:
      fill('M26 74 C34 44 44 20 66 8 C62 22 70 46 78 74 Z', AppSceneColors.hatOrange);
      fill('M28 64 H76 L78 76 H26 Z', AppSceneColors.hatViolet);
      fill('M4 80 C24 68 80 68 98 80 C96 88 84 92 50 92 C16 92 6 88 4 80 Z',
          AppSceneColors.hatOrange);
  }
  canvas.restore();
}

/// One shape of the head in the 954 x 880 box of the drawings: filled, or a
/// round line when [stroke] is given.
class _Piece {
  const _Piece(this.path, {this.paper = false, this.stroke = 0, this.scale = 1, this.dx = 0, this.dy = 0});

  final String path;
  final bool paper;
  final double stroke;
  final double scale;
  final double dx;
  final double dy;
}

const _moods = <QuokkaMood, List<_Piece>>{
  QuokkaMood.smile: [
    _Piece(_p0, paper: true),
    _Piece(_p1),
    _Piece(_p2),
    _Piece(_p3),
    _Piece(_p4, paper: true),
    _Piece(_p5, paper: true),
    _Piece(_p6),
    _Piece(_p7, paper: true),
    _Piece(_p8, paper: true),
    _Piece(_p9),
    _Piece(_p10),
    _Piece(_p11, paper: true),
  ],
  QuokkaMood.happy: [
    _Piece(_p0, paper: true),
    _Piece(_p1),
    _Piece(_p2),
    _Piece(_p12, stroke: 27),
    _Piece(_p13, stroke: 27),
    _Piece(_p9),
    _Piece(_p10),
    _Piece(_p11, paper: true),
  ],
  QuokkaMood.curious: [
    _Piece(_p0, paper: true),
    _Piece(_p1),
    _Piece(_p2),
    _Piece(_p3, scale: 1.14, dx: -68.32, dy: -70.12),
    _Piece(_p4, paper: true, scale: 1.14, dx: -68.32, dy: -70.12),
    _Piece(_p5, paper: true, scale: 1.14, dx: -68.32, dy: -70.12),
    _Piece(_p6),
    _Piece(_p7, paper: true),
    _Piece(_p8, paper: true),
    _Piece(_p14, stroke: 19),
    _Piece(_p9),
    _Piece(_p15, stroke: 25),
    _Piece(_p16, stroke: 25),
  ],
  QuokkaMood.thinking: [
    _Piece(_p0, paper: true),
    _Piece(_p1),
    _Piece(_p2),
    _Piece(_p3, scale: 0.96, dx: 19.52, dy: 18.32),
    _Piece(_p4, paper: true, scale: 0.96, dx: 29.12, dy: 11.6),
    _Piece(_p5, paper: true, scale: 0.96, dx: 29.12, dy: 11.6),
    _Piece(_p6, scale: 0.96, dx: 30.6, dy: 18.32),
    _Piece(_p7, paper: true, scale: 0.96, dx: 40.2, dy: 11.6),
    _Piece(_p8, paper: true, scale: 0.96, dx: 40.2, dy: 11.6),
    _Piece(_p17, stroke: 19),
    _Piece(_p18, stroke: 19),
    _Piece(_p9),
    _Piece(_p19, stroke: 25),
    _Piece(_p20, stroke: 25),
  ],
  QuokkaMood.reassuring: [
    _Piece(_p0, paper: true),
    _Piece(_p1),
    _Piece(_p2),
    _Piece(_p3),
    _Piece(_p4, paper: true, dy: 3),
    _Piece(_p5, paper: true, dy: 3),
    _Piece(_p6),
    _Piece(_p7, paper: true, dy: 3),
    _Piece(_p8, paper: true, dy: 3),
    _Piece(_p21, stroke: 19),
    _Piece(_p22, stroke: 19),
    _Piece(_p9),
    _Piece(_p15, stroke: 25),
    _Piece(_p16, stroke: 25),
  ],
  QuokkaMood.surprised: [
    _Piece(_p0, paper: true),
    _Piece(_p1),
    _Piece(_p2),
    _Piece(_p3, scale: 1.2, dx: -97.6, dy: -101.6),
    _Piece(_p4, paper: true, scale: 1.2, dx: -97.6, dy: -101.6),
    _Piece(_p5, paper: true, scale: 1.2, dx: -97.6, dy: -101.6),
    _Piece(_p6, scale: 1.2, dx: -153, dy: -101.6),
    _Piece(_p7, paper: true, scale: 1.2, dx: -153, dy: -101.6),
    _Piece(_p8, paper: true, scale: 1.2, dx: -153, dy: -101.6),
    _Piece(_p23, stroke: 19),
    _Piece(_p24, stroke: 19),
    _Piece(_p9),
    _Piece(_p25, stroke: 25),
    _Piece(_p26),
    _Piece(_p27, paper: true),
  ],
  QuokkaMood.attentive: [
    _Piece(_p0, paper: true),
    _Piece(_p1),
    _Piece(_p2),
    _Piece(_p3, scale: 1.08, dx: -39.04, dy: -40.64),
    _Piece(_p4, paper: true, scale: 1.08, dx: -39.04, dy: -40.64),
    _Piece(_p5, paper: true, scale: 1.08, dx: -39.04, dy: -40.64),
    _Piece(_p6, scale: 1.08, dx: -61.2, dy: -40.64),
    _Piece(_p7, paper: true, scale: 1.08, dx: -61.2, dy: -40.64),
    _Piece(_p8, paper: true, scale: 1.08, dx: -61.2, dy: -40.64),
    _Piece(_p28, stroke: 19),
    _Piece(_p29, stroke: 19),
    _Piece(_p9),
    _Piece(_p30, stroke: 25),
    _Piece(_p31, stroke: 25),
  ],
};

const _p0 =
    'M510.17 886.3C504.66 885.93 496.95 885.07 492.17 884.29C489.97 883.93 487.27 883.49 486.17 8'
    '83.31C482.11 882.64 473.39 880.64 469.67 879.52C468.84 879.27 466.44 878.59 464.33 878.01C45'
    '6.95 875.96 450.74 873.82 439.65 869.5C433.48 867.09 420.33 860.86 414.83 857.73C404.88 852.'
    '08 399.45 848.76 392.17 843.87C371.58 830.05 350.33 810.35 334.62 790.5C313.64 763.99 299.13'
    ' 731.05 295.34 701.31C295.15 699.77 294.84 697.6 294.66 696.5C294.2 693.68 293.9 675.24 294.'
    '23 670.77C294.64 665.39 294.52 665.3 291.26 668.42C284.95 674.45 278.93 684.38 275.79 693.92'
    'C274.19 698.75 273.94 698.77 271.84 694.25C260.45 669.84 259.48 643.62 268.95 616.24C277.05 '
    '592.85 293.71 569.3 314.5 551.85C321.39 546.07 321.36 545.94 313.44 547.52C304.42 549.31 293'
    '.61 553.84 284.82 559.5C281.14 561.86 275.26 566.09 273.58 567.57C271.2 569.67 270.94 569.1 '
    '271.98 564.0C274.04 553.92 278.89 540.94 285.5 527.83C293.33 512.3 305.41 493.76 316.28 480.'
    '6C317.44 479.2 319.77 476.25 321.45 474.05C323.13 471.86 327.04 466.94 330.15 463.13C333.25 '
    '459.32 336.54 455.22 337.46 454.02C338.38 452.82 339.96 450.85 340.98 449.66C343.86 446.28 3'
    '54.67 431.83 354.67 431.36C354.67 431.13 352.9 429.12 350.74 426.89C313.44 388.36 288.48 338'
    '.7 282.15 290.45C279.73 271.98 280.34 249.07 283.71 231.83C292.41 187.31 314.43 152.24 347.0'
    '8 130.91C351.05 128.32 362.54 122.3 366.67 120.65C374.6 117.48 385.24 114.63 394.83 113.1C39'
    '9.53 112.36 419.32 112.25 424.33 112.94C454.03 117.03 483.04 130.76 507.33 152.21C512.76 157'
    '.0 524.46 168.96 527.99 173.33C532.09 178.39 534.94 182.07 536.58 184.37C537.53 185.73 539.5'
    '9 188.63 541.14 190.83C542.7 193.03 545.35 197.16 547.03 200.0C548.71 202.84 550.42 205.69 5'
    '50.82 206.33C552.4 208.84 557.1 217.79 559.83 223.5C564.24 232.69 564.13 232.5 564.84 232.5C'
    '565.28 232.5 566.38 231.24 568.34 228.46C579.95 212.02 592.79 199.64 608.69 189.57C622.45 18'
    '0.84 635.45 175.86 651.17 173.27C654.92 172.65 669.69 172.68 672.92 173.3C676.91 174.08 676.'
    '91 174.07 671.69 178.5C659.84 188.55 646.23 209.1 642.49 222.6C641.74 225.3 642.09 225.81 64'
    '3.9 224.6C658.24 215.05 670.76 209.99 683.33 208.66C689.31 208.03 689.81 208.3 687.99 211.19'
    'C684.24 217.14 680.24 224.85 678.23 230.0C676.7 233.94 675.18 239.32 675.52 239.65C675.97 24'
    '0.1 685.75 240.5 686.47 240.1C686.78 239.93 688.43 236.56 690.13 232.63C699.05 211.96 710.99'
    ' 192.4 725.43 174.83C733.21 165.36 747.95 151.25 757.0 144.61C758.38 143.6 760.93 141.72 762'
    '.67 140.43C772.4 133.24 788.96 124.63 801.06 120.46C831.85 109.87 860.77 110.58 887.66 122.5'
    '8C891.55 124.32 902.75 130.34 905.23 132.04C918.28 140.93 932.09 154.48 939.83 166.0C940.63 '
    '167.19 941.87 168.99 942.58 170.0C950.97 181.9 960.78 204.34 964.47 220.13C965.48 224.42 965'
    '.89 226.29 966.98 231.64C970.29 247.84 970.78 272.95 968.15 291.0C965.02 312.45 959.87 330.6'
    '2 951.49 349.83C946.82 360.54 946.13 361.95 939.51 374.0C934.89 382.43 926.03 395.9 920.19 4'
    '03.38C918.53 405.51 916.19 408.51 915.0 410.04C912.07 413.82 906.2 420.5 900.8 426.22C897.93'
    ' 429.26 896.33 431.2 896.33 431.66C896.33 432.77 904.46 443.74 916.83 459.33C919.23 462.36 9'
    '22.35 466.33 923.76 468.17C925.17 470.0 927.38 472.85 928.68 474.5C931.83 478.51 938.07 486.'
    '83 940.56 490.33C946.01 498.03 948.29 501.5 954.01 510.83C960.78 521.89 968.4 537.71 971.76 '
    '547.67C974.67 556.32 977.65 567.89 977.17 568.67C976.87 569.14 976.28 568.75 972.83 565.83C9'
    '61.93 556.58 946.12 548.79 935.24 547.3C931.21 546.74 931.11 547.02 934.24 550.01C947.8 562.'
    '93 950.92 566.3 959.51 577.33C964.97 584.34 972.83 597.76 976.54 606.41C986.09 628.72 988.67'
    ' 652.78 983.81 674.33C983.5 675.71 983.06 677.67 982.83 678.7C981.84 683.16 980.22 687.69 97'
    '6.66 695.93C975.53 698.55 975.17 698.19 973.19 692.5C969.64 682.31 966.41 676.58 960.17 669.'
    '35C956.44 665.04 956.56 664.77 956.64 677.5C956.73 693.11 955.79 701.47 952.28 716.0C942.65 '
    '755.94 916.39 797.09 880.5 828.51C867.83 839.6 853.46 849.74 837.52 858.83C835.55 859.96 823'
    '.52 865.96 820.01 867.57C809.48 872.4 793.62 877.85 782.33 880.52C780.41 880.97 778.23 881.4'
    '9 777.5 881.67C759.54 886.05 733.05 887.65 714.67 885.46C682.06 881.59 653.51 868.77 630.55 '
    '847.71C628.93 846.22 627.45 845.0 627.27 845.0C627.08 845.0 625.86 846.02 624.55 847.27C617.'
    '4 854.1 606.12 862.7 598.67 867.02C596.1 868.5 583.2 875.0 582.82 875.0C582.7 875.0 581.44 8'
    '75.51 580.02 876.14C577.8 877.11 570.16 879.73 564.5 881.44C562.07 882.18 557.61 883.21 554.'
    '17 883.83C552.52 884.12 550.42 884.5 549.5 884.67C540.24 886.4 522.52 887.13 510.17 886.3Z';
const _p1 =
    'M387.86 379.93C390.77 375.27 393.07 371.78 400.8 360.35C409.49 347.5 421.67 331.67 430.67 32'
    '1.5C456.33 292.5 482.12 271.57 510.83 256.43C518.31 252.49 517.95 253.17 514.97 248.52C497.2'
    '7 220.89 466.63 197.34 436.17 187.94C406.2 178.7 378.65 185.54 360.44 206.77C348.83 220.31 3'
    '41.36 238.06 338.26 259.5C337.19 266.88 337.2 283.37 338.28 291.33C340.46 307.51 344.67 321.'
    '79 351.74 337.0C352.3 338.19 353.24 340.22 353.83 341.5C355.86 345.9 362.98 358.17 366.3 363'
    '.0C372.97 372.71 382.93 384.67 384.33 384.67C384.73 384.67 385.87 383.14 387.86 379.93Z';
const _p2 =
    'M870.67 381.25C880.26 370.62 892.24 352.55 898.24 339.67C911.85 310.43 916.58 283.11 912.67 '
    '256.33C911.21 246.31 906.76 232.37 902.11 223.27C886.5 192.71 860.05 179.27 827.83 185.54C82'
    '2.28 186.62 816.66 188.15 813.33 189.48C812.69 189.74 810.37 190.65 808.17 191.52C783.29 201'
    '.26 757.14 222.78 739.43 248.11C737.74 250.53 736.35 252.83 736.35 253.22C736.34 253.81 737.'
    '02 254.31 739.92 255.85C746.92 259.57 750.23 261.49 755.65 264.92C789.87 286.64 822.63 319.5'
    '4 849.95 359.61C851.9 362.48 853.91 365.43 854.42 366.17C857.27 370.34 859.49 373.78 862.6 3'
    '78.83C865.84 384.11 866.47 384.98 867.06 384.99C867.19 385.0 868.81 383.31 870.67 381.25Z';
const _p3 =
    'M458.96 508.68C462.21 507.85 467.84 505.91 473.95 503.52C487.48 498.23 502.94 494.96 519.0 4'
    '94.0C526.89 493.53 530.05 492.5 534.06 489.09C540.58 483.54 543.67 474.61 543.66 461.38C543.'
    '65 438.86 530.78 415.41 513.68 406.76C497.34 398.5 477.65 402.12 461.33 416.4C451.52 424.99 '
    '442.3 439.81 437.14 455.3C435.11 461.4 434.39 464.86 433.32 473.83C431.88 485.9 435.6 499.23'
    ' 441.9 504.63C446.74 508.77 452.89 510.23 458.96 508.68Z';
const _p4 =
    'M497.08 449.63C487.2 447.98 480.89 439.45 482.28 429.62C484.39 414.67 504.27 408.97 513.82 4'
    '20.57C517.57 425.12 518.76 430.25 517.35 435.75C515.44 443.25 510.32 448.03 502.63 449.49C49'
    '9.66 450.05 499.61 450.05 497.08 449.63Z';
const _p5 =
    'M461.59 482.76C451.91 479.13 453.74 464.69 464.0 463.76C469.67 463.24 473.9 467.1 474.26 473'
    '.09C474.41 475.48 474.34 475.84 473.37 477.8C471.26 482.11 465.88 484.37 461.59 482.76Z';
const _p6 =
    'M805.24 508.47C818.72 503.22 823.54 483.29 817.06 459.65C811.54 439.51 798.03 420.41 782.83 '
    '411.24C768.65 402.69 752.92 401.25 740.15 407.34C726.2 414.0 715.52 429.46 711.5 448.83C707.'
    '43 468.45 712.51 486.65 723.66 492.33C725.83 493.44 728.41 493.99 732.97 494.34C737.47 494.6'
    '8 738.68 494.82 746.67 495.85C758.36 497.37 770.67 500.72 788.17 507.15C795.58 509.87 800.64'
    ' 510.26 805.24 508.47Z';
const _p7 =
    'M756.75 449.5C748.41 447.46 742.67 440.38 742.67 432.13C742.67 419.05 756.24 410.68 768.23 4'
    '16.37C779.62 421.78 782.17 436.41 773.19 444.93C768.76 449.14 762.45 450.89 756.75 449.5Z';
const _p8 =
    'M784.39 482.31C776.86 478.55 777.49 467.6 785.4 464.64C791.87 462.22 798.46 466.85 798.49 47'
    '3.83C798.52 481.07 790.98 485.6 784.39 482.31Z';
const _p9 =
    'M643.17 586.52C662.56 578.63 684.14 559.7 694.13 541.83C704.63 523.03 699.15 507.07 678.81 4'
    '97.18C667.97 491.91 658.6 489.14 643.83 486.84C619.34 483.03 587.2 488.81 569.83 500.14C552.'
    '13 511.7 550.08 528.17 563.9 547.92C575.55 564.56 593.06 578.92 610.58 586.19C620 594 634 59'
    '4 643.17 586.52Z';
const _p10 =
    'M633.83 781.16C643.85 779.46 649.89 776.8 658.5 770.31C666.42 764.34 676.56 752.83 682.8 742'
    '.74C684.13 740.59 685.77 737.97 686.45 736.92C694.95 723.74 707.53 692.1 714.01 667.6C714.55'
    ' 665.53 715.59 661.58 716.31 658.83C717.49 654.32 719.37 647.36 720.92 641.73C721.63 639.17 '
    '722.0 638.83 726.0 637.04C748.75 626.87 764.73 606.56 764.71 587.83C764.7 578.41 760.69 571.'
    '49 754.07 569.48C749.0 567.95 743.08 570.75 741.15 575.6C740.57 577.06 740.57 577.4 741.2 58'
    '4.83C742.28 597.62 722.58 616.16 703.67 620.16C694.34 622.14 689.73 622.31 680.83 621.0C662.'
    '28 618.28 645.23 605.58 640.63 591.07C639.67 588.05 639.75 587.91 643.17 586.52C662.56 578.6'
    '3 684.14 559.7 694.13 541.83C704.63 523.03 699.15 507.07 678.81 497.18C667.97 491.91 658.6 4'
    '89.14 643.83 486.84C619.34 483.03 587.2 488.81 569.83 500.14C552.13 511.7 550.08 528.17 563.'
    '9 547.92C575.55 564.56 593.06 578.92 610.58 586.19C614.1 587.66 614.29 587.93 613.48 590.42C'
    '609.34 603.05 595.64 615.09 580.42 619.47C560.83 625.12 538.35 619.6 523.8 605.58C514.88 596'
    '.99 511.44 589.27 513.2 581.77C514.18 577.56 513.0 573.37 510.25 571.35C505.2 567.63 498.39 '
    '568.42 494.0 573.23C489.17 578.52 487.77 588.05 490.44 597.44C495.01 613.45 509.12 628.34 52'
    '7.67 636.7C533.1 639.16 533.08 639.13 533.78 642.22C535.19 648.38 536.88 655.06 539.06 663.1'
    '7C540.35 667.93 541.51 672.28 541.65 672.83C544.21 682.71 549.03 696.79 554.43 710.17C556.11'
    ' 714.34 561.38 725.23 564.31 730.6C575.82 751.69 590.8 768.14 605.5 775.82C614.8 780.68 625.'
    '16 782.63 633.83 781.16Z';
const _p11 =
    'M622.03 759.64C610.84 757.66 601.43 750.72 593.54 738.61C582.84 722.18 575.3 694.61 575.3 67'
    '1.83C575.29 654.24 577.72 647.91 586.02 643.88C597.66 638.22 616.09 634.48 629.0 635.14C636.'
    '53 635.53 639.78 635.94 649.17 637.68C657.14 639.16 668.81 643.63 672.7 646.7C676.63 649.8 6'
    '78.56 655.87 679.31 667.5C680.53 686.31 674.71 713.35 665.77 730.5C657.93 745.52 648.68 754.'
    '6 637.42 758.34C633.35 759.7 632.96 759.76 628.5 759.86C625.93 759.92 623.02 759.82 622.03 7'
    '59.64Z';
const _p12 =
    'M438 472C458 425 518 425 538 472';
const _p13 =
    'M715 472C735 425 795 425 815 472';
const _p14 =
    'M432 366C452 338 505 332 535 350';
const _p15 =
    'M502 582C500 612 545 642 580 634C602 629 622 614 627 590';
const _p16 =
    'M752 582C754 612 709 642 674 634C652 629 632 614 627 590';
const _p17 =
    'M438 383C458 362 505 358 532 374';
const _p18 =
    'M722 390C745 382 790 382 815 392';
const _p19 =
    'M627 590V632';
const _p20 =
    'M586 642C616 642 652 636 680 616';
const _p21 =
    'M444 386C462 368 495 358 526 356';
const _p22 =
    'M728 356C759 358 792 368 810 386';
const _p23 =
    'M440 346C460 322 505 320 530 336';
const _p24 =
    'M724 336C749 320 794 322 814 346';
const _p25 =
    'M627 590V612';
const _p26 =
    'M575 672A52 64 0 1 0 679 672A52 64 0 1 0 575 672Z';
const _p27 =
    'M596 694A31 33 0 1 0 658 694A31 33 0 1 0 596 694Z';
const _p28 =
    'M440 362C465 356 505 356 532 362';
const _p29 =
    'M722 362C749 356 789 356 814 362';
const _p30 =
    'M627 590V626';
const _p31 =
    'M574 630C600 638 654 638 680 630';
