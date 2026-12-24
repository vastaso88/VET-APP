import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A title with no word cut in two: when the longest does not fit on a line, the
/// text gets as much smaller as it needs, and no more (never under [_smallest]).
class WholeWordsText extends StatelessWidget {
  const WholeWordsText(this.text, {super.key, required this.style, this.maxLines});

  final String text;
  final TextStyle style;
  final int? maxLines;

  static const _smallest = 14.0;

  @override
  Widget build(BuildContext context) {
    // The words are measured: again when the app's own font arrives.
    return ListenableBuilder(
      listenable: PaintingBinding.instance.systemFonts,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final scaler = MediaQuery.textScalerOf(context);
          final whole = DefaultTextStyle.of(context).style.merge(style);
          final widest = text
              .split(RegExp(r'\s+'))
              .map((word) => TextPainter.computeWidth(
                    text: TextSpan(text: word, style: whole),
                    textDirection: Directionality.of(context),
                    textScaler: scaler,
                    maxLines: 1,
                  ))
              .fold<double>(0, math.max);
          final fits = widest <= constraints.maxWidth;
          final size = style.fontSize!;
          return Text(
            text,
            style: style,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            textScaler: fits
                ? scaler
                : TextScaler.linear(
                    math.max(scaler.scale(size) * constraints.maxWidth / widest * 0.99, _smallest) /
                        size),
          );
        },
      ),
    );
  }
}
