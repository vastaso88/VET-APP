import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../design_system/island/island_landscape.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';

/// The header of the animal's page, a sliver. Open, it is the island with the animal
/// large in front of the sun; as the page scrolls the animal shrinks and slides next to
/// the arrow, the name goes up beside it and only a low bar stays. It opens again on the
/// way back up. On a small phone, or with large text, the animal is in the bar from the
/// start ([large] false) and only the words fold away.
class PetCollapsingHeader extends StatelessWidget {
  const PetCollapsingHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.animal,
    required this.large,
    required this.onBack,
    required this.onAnimal,
    required this.animalLabel,
    required this.hint,
    this.hintIsWarning = false,
    required this.actions,
  });

  final String title;
  final String subtitle;

  /// The animal, for how much the header is folded (0 open, 1 only the bar): scaled to
  /// the room it has at every moment.
  final Widget Function(double folded) animal;
  final bool large;
  final VoidCallback onBack;
  final VoidCallback onAnimal;

  /// What a screen reader says of [onAnimal].
  final String animalLabel;

  /// Under the words, with an arrow: what [onAnimal] opens, or what is missing there.
  final String hint;
  final bool hintIsWarning;

  /// Icons as letters: measured and wrapped with the words.
  TextSpan _hintSpan(TextStyle style) {
    TextSpan icon(IconData icon) => TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(fontFamily: icon.fontFamily, fontSize: 18, fontWeight: FontWeight.w400),
        );
    return TextSpan(
      style: style.copyWith(fontWeight: FontWeight.w700),
      children: [
        if (hintIsWarning) ...[icon(Icons.info_outline_rounded), const TextSpan(text: ' ')],
        TextSpan(text: hint),
        icon(Icons.chevron_right_rounded),
      ],
    );
  }
  final List<Widget> actions;

  /// The animal when all is open, in front of the sun.
  static const animalSize = 112.0;
  static const _sunCentre = 304.0;
  static const _command = 48.0;
  static const _small = 40.0;
  static const _sea = 58.0;
  static const _wave = 22.0;
  static const _lowWave = 14.0;

  /// What stays when all is folded, under the phone's status bar.
  static double barHeight(BuildContext context) =>
      MediaQuery.paddingOf(context).top + PageHeader.top + _command + _lowWave;

  @override
  Widget build(BuildContext context) {
    // The words are measured: again when the app's own font arrives.
    return ListenableBuilder(
      listenable: PaintingBinding.instance.systemFonts,
      builder: (context, _) => SliverLayoutBuilder(
        builder: (context, constraints) => _sliver(context, constraints.crossAxisExtent),
      ),
    );
  }

  Widget _sliver(BuildContext context, double screen) {
    final safe = MediaQuery.paddingOf(context);
    final width = screen - safe.horizontal - 2 * AppSpacing.page;
    final base = DefaultTextStyle.of(context).style;
    final scaler = PageHeader.titleScaler(context);
    final barStyle = base.merge(AppTextStyles.heading).copyWith(color: AppColors.onSky);
    final room = width - 2 * (_command + AppSpacing.sm) - actions.length * _command;

    TextPainter measure(
            String text, TextStyle style, TextScaler scaler, double width, int? lines) =>
        TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: lines,
        )..layout(maxWidth: math.max(0, width));

    // Short enough for the bar, and no large animal: the name is always there.
    final one = measure(title, barStyle, scaler, room, 1);
    final inBar = !large && !one.didExceedMaxLines;
    one.dispose();

    final words = large ? width - animalSize - AppSpacing.xxxl : width;
    final titleStyle = large
        ? base.merge(AppTextStyles.display).copyWith(fontSize: 34, color: AppColors.onSky)
        : barStyle;
    final titleScaler = PageHeader.wordFits(context, title, titleStyle, scaler, words);
    final subtitleStyle = base.merge(AppTextStyles.bodySmall).copyWith(color: AppColors.onSky);

    var open = safe.top + PageHeader.top + _command;
    if (!inBar) {
      final painter = measure(title, titleStyle, titleScaler, words, 4);
      open += AppSpacing.sm + painter.height;
      painter.dispose();
    }
    if (subtitle.isNotEmpty) {
      final painter =
          measure(subtitle, subtitleStyle, MediaQuery.textScalerOf(context), words, null);
      open += AppSpacing.xs + painter.height;
      painter.dispose();
    }
    final hintPainter = TextPainter(
      text: _hintSpan(subtitleStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: math.max(0, words));
    open += AppSpacing.xs + hintPainter.height;
    hintPainter.dispose();
    open += large ? _sea + AppSpacing.sm : _wave;
    if (large) {
      // The animal never touches the round commands above it.
      open = math.max(
          open, safe.top + PageHeader.top + _command + animalSize + AppSpacing.lg + 4);
    }
    final low = barHeight(context);

    return SliverPersistentHeader(
      pinned: true,
      delegate: _Delegate(
        low: low,
        open: math.max(low, open.ceilToDouble()),
        builder: (context, folded) => _paint(
          context,
          folded: folded,
          low: low,
          open: math.max(low, open.ceilToDouble()),
          screen: screen,
          safe: safe,
          inBar: inBar,
          words: words,
          barStyle: barStyle,
          barScaler: scaler,
          titleStyle: titleStyle,
          titleScaler: titleScaler,
          subtitleStyle: subtitleStyle,
        ),
      ),
    );
  }

  /// [folded]: 0 open, 1 only the bar.
  Widget _paint(
    BuildContext context, {
    required double folded,
    required double low,
    required double open,
    required double screen,
    required EdgeInsets safe,
    required bool inBar,
    required double words,
    required TextStyle barStyle,
    required TextScaler barScaler,
    required TextStyle titleStyle,
    required TextScaler titleScaler,
    required TextStyle subtitleStyle,
  }) {
    final left = safe.left + AppSpacing.page;
    final row = safe.top + PageHeader.top;
    final beside = Rect.fromLTWH(
        left + _command + AppSpacing.sm, row + (_command - _small) / 2, _small, _small);
    final inSun = Rect.fromLTWH(
      screen * _sunCentre / islandDesignWidth - animalSize / 2,
      open - animalSize - AppSpacing.lg,
      animalSize,
      animalSize,
    );
    final at = large ? Rect.lerp(inSun, beside, folded)! : beside;
    // The words under the bar go first; the name in the bar comes when they are gone.
    final below = (1 - folded * 4).clamp(0.0, 1.0);
    final above = inBar ? 1.0 : ((folded - 0.6) / 0.4).clamp(0.0, 1.0);

    Widget name(Widget text) => Semantics(header: true, namesRoute: true, child: text);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: PageHeader.overlay,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: AppColors.sky)),
            // It goes up with the page, and fades into the plain sky of the bar.
            if (large && folded < 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: open,
                child: Opacity(
                  opacity: ((1 - folded) * 2).clamp(0.0, 1.0),
                  child: IslandLandscape(
                    height: open,
                    horizon: open - _sea,
                    shoreScale: 0.28,
                    leftShore: false,
                    // It sets as the page goes up, so that the top edge never cuts it.
                    sun: Offset(_sunCentre, open - _sea + folded * 140),
                    sunRadius: 66,
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IslandWave(
                  color: AppColors.background, height: lerpDouble(_wave, _lowWave, folded)!),
            ),
            if (below > 0)
              Positioned(
                left: left,
                width: words,
                top: row + _command - folded * (open - low),
                child: Opacity(
                  opacity: below,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!inBar) ...[
                        const SizedBox(height: AppSpacing.sm),
                        name(Text(title,
                            style: titleStyle,
                            textScaler: titleScaler,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis)),
                      ],
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(subtitle, style: subtitleStyle),
                      ],
                      const SizedBox(height: AppSpacing.xs),
                      // For the eyes: a screen reader has it on the animal.
                      ExcludeSemantics(
                        child: GestureDetector(
                          key: const ValueKey('pet-header-hint'),
                          behavior: HitTestBehavior.opaque,
                          onTap: onAnimal,
                          child: Text.rich(_hintSpan(subtitleStyle), style: subtitleStyle),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // The commands, always where they were.
            Positioned(
              left: left,
              right: safe.right + AppSpacing.page,
              top: row,
              height: _command,
              child: Row(
                children: [
                  OutlineIconButton(
                    tooltip: context.l10n.commonBack,
                    onPressed: onBack,
                    icon: Icons.arrow_back_rounded,
                  ),
                  const SizedBox(width: AppSpacing.sm + _command + AppSpacing.sm),
                  Expanded(
                    child: inBar || below == 0
                        ? Opacity(
                            opacity: above,
                            // It comes in behind the animal, never under it.
                            child: Padding(
                              padding: EdgeInsets.only(left: math.max(0, at.right - beside.right)),
                              child: name(Text(title,
                                  style: barStyle,
                                  textScaler: barScaler,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.fade)),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  ...actions,
                ],
              ),
            ),
            Positioned.fromRect(
              // At least as large as a finger.
              rect: at.inflate((_command - _small) / 2),
              child: Semantics(
                button: true,
                label: hintIsWarning ? '$animalLabel, $hint' : animalLabel,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAnimal,
                  child: Padding(
                    padding: const EdgeInsets.all((_command - _small) / 2),
                    child: FittedBox(child: animal(large ? folded : 1)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Delegate extends SliverPersistentHeaderDelegate {
  const _Delegate({required this.low, required this.open, required this.builder});

  final double low;
  final double open;
  final Widget Function(BuildContext context, double folded) builder;

  @override
  double get minExtent => low;

  @override
  double get maxExtent => open;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => SizedBox.expand(
        child: builder(context, open == low ? 1 : (shrinkOffset / (open - low)).clamp(0.0, 1.0)),
      );

  // The builder closes over the words and the animal: they may have changed.
  @override
  bool shouldRebuild(_Delegate old) => true;
}
