import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../design_system/tokens/app_colors.dart';
import '../../l10n/l10n.dart';

/// The compass of a map that two fingers can turn: its needle points to the north, and a
/// tap turns the map back with the north up. Only there once the map is turned, as in the
/// maps everyone knows. To be put among the children of [FlutterMap].
class NorthUpButton extends StatefulWidget {
  const NorthUpButton({super.key, this.top = 16, this.right = 16});

  final double top;
  final double right;

  @override
  State<NorthUpButton> createState() => _NorthUpButtonState();
}

class _NorthUpButtonState extends State<NorthUpButton> with SingleTickerProviderStateMixin {
  late final AnimationController _turning;

  @override
  void initState() {
    super.initState();
    // Not at its first use: on a map never turned that would be in dispose, too late.
    _turning = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
  }

  @override
  void dispose() {
    _turning.dispose();
    super.dispose();
  }

  Future<void> _turn() async {
    final controller = MapController.of(context);
    final from = degreesFromNorth(MapCamera.of(context).rotation);
    if (_turning.isAnimating) return;
    if (!MediaQuery.disableAnimationsOf(context)) {
      void step() =>
          controller.rotate(from * (1 - Curves.easeOut.transform(_turning.value)));
      _turning.addListener(step);
      try {
        await _turning.forward(from: 0).orCancel;
      } on TickerCanceled {
        // The page was closed meanwhile.
        return;
      } finally {
        _turning.removeListener(step);
      }
    }
    controller.rotate(0);
  }

  @override
  Widget build(BuildContext context) {
    final rotation = MapCamera.of(context).rotation;
    if (degreesFromNorth(rotation).abs() < 0.5) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: EdgeInsets.only(top: widget.top, right: widget.right),
        child: FloatingActionButton.small(
          heroTag: null,
          tooltip: context.l10n.mapNorthUp,
          onPressed: _turn,
          backgroundColor: AppColors.surface,
          elevation: 3,
          child: Transform.rotate(
            angle: rotation * math.pi / 180,
            child: const CustomPaint(size: Size(14, 28), painter: _NeedlePainter()),
          ),
        ),
      ),
    );
  }
}

/// How far the map is turned, by the shorter way: between -180 and 180.
double degreesFromNorth(double rotation) {
  final turned = rotation % 360;
  return turned > 180 ? turned - 360 : turned;
}

/// The needle of a compass: the half of the north red, the other grey.
class _NeedlePainter extends CustomPainter {
  const _NeedlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    Path half(double tip) => Path()
      ..moveTo(size.width / 2, tip)
      ..lineTo(size.width, middle)
      ..lineTo(0, middle)
      ..close();
    canvas
      ..drawPath(half(0), Paint()..color = AppColors.danger)
      ..drawPath(half(size.height), Paint()..color = AppColors.secondaryText);
  }

  @override
  bool shouldRepaint(_NeedlePainter oldDelegate) => false;
}
