import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The width of the longest word of [texts], as [style] shows them here.
double widestWord(BuildContext context, Iterable<String> texts, TextStyle style) {
  return texts
      .expand((text) => text.split(RegExp(r'\s+')))
      .map((word) => _width(context, word, style))
      .fold<double>(0, math.max);
}

double _width(BuildContext context, String text, TextStyle style) => TextPainter.computeWidth(
      text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );

/// Chooses between two layouts by the words: [builder] is told whether every word
/// of [texts] fits whole in [room], given the width there is. Large text, a narrow
/// phone and a longer language all count, with no threshold to guess.
class WordsFitBuilder extends StatelessWidget {
  const WordsFitBuilder({
    super.key,
    required this.texts,
    required this.room,
    required this.builder,
  });

  final List<(String text, TextStyle style)> texts;

  /// The width left to a word when the whole is as wide as given.
  final double Function(double width) room;
  final Widget Function(BuildContext context, bool fits) builder;

  @override
  Widget build(BuildContext context) {
    // The words are measured: again when the app's own font arrives.
    return ListenableBuilder(
      listenable: PaintingBinding.instance.systemFonts,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final available = room(constraints.maxWidth);
          return builder(
            context,
            texts.every((entry) => widestWord(context, [entry.$1], entry.$2) <= available),
          );
        },
      ),
    );
  }
}

/// A title with no word cut in two: when the longest does not fit on a line, the
/// text gets as much smaller as it needs, and no more (never under [_smallest]).
/// With one line ([maxLines]) it is the whole text that must fit.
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
          final widest = maxLines == 1
              ? _width(context, text, style)
              : widestWord(context, [text], style);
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
