import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/atoms/outline_icon_button.dart';
import '../../design_system/island/island_landscape.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_text_styles.dart';
import '../../l10n/l10n.dart';
import 'content_width.dart';

/// What stands behind a [PageHeader].
enum HeaderGround {
  /// The sky of the season, closed by a wave of the page's colour.
  sky,

  /// The same sky down to the sea, with the sun on the horizon and the two shores:
  /// the main pages.
  island,
}

/// The one header of the app's pages: the arrow in a circle, the title big next to
/// it, at most a couple of round commands on the right, on the sky of the season.
/// Either the `appBar` of a Scaffold or the first thing of an [IslandPage]. The title is never shortened for lack of room: when it
/// does not fit beside the arrow it goes below, across the full width, and no word
/// of it is broken.
class PageHeader extends StatelessWidget implements PreferredSizeWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.badge,
    this.actions = const [],
    this.showBack,
    this.onBack,
    this.root = false,
    this.ground = HeaderGround.sky,
    this.below,
    this.face,
    this.portrait,
    this.waveColor,
  });

  final String title;
  final String? subtitle;

  /// The face of the animal the page is about, before the title.
  final Widget? badge;

  /// Round commands, 48 px each ([OutlineIconButton]).
  final List<Widget> actions;

  /// Null (the default): the arrow is there when the page can be left.
  final bool? showBack;

  /// What the arrow does; by default it goes back.
  final VoidCallback? onBack;

  /// A page of the bar at the bottom: a bigger title, at the same height on all.
  final bool root;

  final HeaderGround ground;

  /// A second line across the full width, under the title (the month with its arrows).
  final Widget? below;

  /// In the water, cut by the wave (only with [HeaderGround.island]).
  final Widget? face;

  /// The animal the page is about, large in front of the sun, beside a larger title
  /// (with [HeaderGround.island]; [portraitSize] wide). In place of [badge].
  final Widget? portrait;

  static const portraitSize = 112.0;
  static const portraitCentre = 304.0;
  static const _sunCentre = 330.0;
  static const _sunRadius = 30.0;

  /// What comes under the header; the page's background when null.
  final Color? waveColor;

  /// Room over the header, the same on every page.
  static const top = AppSpacing.sm;

  static const _wave = 22.0;
  static const _sea = 58.0;

  /// The phone's status bar over the sky.
  static SystemUiOverlayStyle get overlay => overlayOn(AppColors.sky);

  /// Status bar icons that stand out from [ground].
  static SystemUiOverlayStyle overlayOn(Color ground) {
    final dark = ThemeData.estimateBrightnessForColor(ground) == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    );
  }

  static const _command = 48.0;

  /// A title is big enough already: with very large text it grows less than the
  /// rest, as the phone itself does.
  static const _maxTitleScale = 1.6;

  /// The most a Scaffold may give it: it only takes what it needs.
  @override
  Size get preferredSize => const Size.fromHeight(600);

  @override
  Widget build(BuildContext context) {
    final back = showBack ??
        (onBack != null || (ModalRoute.of(context)?.impliesAppBarDismissal ?? false));
    final island = ground == HeaderGround.island;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Stack(
        children: [
          Positioned.fill(
            child: island
                ? ListenableBuilder(
                    listenable: PaintingBinding.instance.systemFonts,
                    builder: (context, _) => LayoutBuilder(
                      builder: (context, box) {
                        final sets = _wordsReachTheMoon(context, box.maxWidth, back);
                        return IslandLandscape(
                          height: box.maxHeight,
                          horizon: math.max(0, box.maxHeight - _sea),
                          shoreScale: 0.28,
                          // Under the title there is only sky.
                          leftShore: false,
                          sun: Offset(portrait == null ? _sunCentre : portraitCentre,
                              math.max(0, box.maxHeight - _sea) + (sets ? _sunRadius - 8 : 0)),
                          // Low on the sea under a second line, never behind its words.
                          sunRadius: portrait != null ? 66 : (below == null ? _sunRadius : 13),
                        );
                      },
                    ),
                  )
                : ColoredBox(color: AppColors.sky),
          ),
          if (island && face != null) Positioned(left: 56, bottom: 0, child: face!),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IslandWave(color: waveColor ?? AppColors.background, height: _wave),
          ),
          if (portrait != null)
            // Centred on the sun of the landscape, that is drawn 390 wide.
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, box) => Stack(
                  children: [
                    Positioned(
                      left: box.maxWidth * portraitCentre / islandDesignWidth - portraitSize / 2,
                      bottom: 16,
                      width: portraitSize,
                      height: portraitSize,
                      child: FittedBox(child: portrait),
                    ),
                  ],
                ),
              ),
            ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                root ? AppSpacing.xl : AppSpacing.page,
                top,
                AppSpacing.page,
                island ? _sea + AppSpacing.sm : _wave,
              ),
              // The title is measured: again when the app's own font arrives.
              child: ListenableBuilder(
                listenable: PaintingBinding.instance.systemFonts,
                builder: (context, _) => LayoutBuilder(
                  builder: (context, constraints) => _build(context, constraints.maxWidth, back),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle get _titleStyle => (root || portrait != null
          ? AppTextStyles.display.copyWith(fontSize: portrait != null ? 34 : 30)
          : AppTextStyles.heading)
      .copyWith(color: AppColors.onSky);

  static TextScaler titleScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _maxTitleScale);

  /// By night the letters are pale, and cannot be read on the moon: with a title
  /// or an e-mail long enough to reach it, only its top stands over the sea.
  bool _wordsReachTheMoon(BuildContext context, double width, bool back) {
    if (!AppColors.scene.night || portrait != null || below != null) return false;
    double end(String text, TextStyle style, TextScaler scaler) => TextPainter.computeWidth(
          text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
          textDirection: Directionality.of(context),
          textScaler: scaler,
        );
    final start = (root ? AppSpacing.xl : AppSpacing.page) + (back ? _command + AppSpacing.sm : 0);
    final longest = math.max(
      end(title, _titleStyle, titleScaler(context)),
      end(subtitle ?? '', AppTextStyles.bodySmall, MediaQuery.textScalerOf(context)),
    );
    return start + longest > _sunCentre * width / islandDesignWidth - _sunRadius - 4;
  }

  Widget _build(BuildContext context, double width, bool back) {
    final style = _titleStyle;
    final scaler = titleScaler(context);
    var beside = width - actions.length * _command;
    if (back) beside -= _command + AppSpacing.sm;
    if (badge != null) beside -= _command + AppSpacing.sm;
    final inRow = portrait == null && _fits(context, style, scaler, beside);
    // Beside the animal, never under it.
    if (portrait != null) width -= portraitSize + AppSpacing.xxxl;

    final hasRow = inRow || back || badge != null || actions.isNotEmpty;
    final titleText = Semantics(
      header: true,
      // As an AppBar does: the reader says the page when it opens.
      namesRoute: switch (defaultTargetPlatform) {
        TargetPlatform.iOS || TargetPlatform.macOS => null,
        _ => true,
      },
      child: Text(
        title,
        style: style,
        textScaler: inRow ? scaler : wordFits(context, title, style, scaler, width),
        // What people write (a listing, an event) has no limit of its own.
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasRow)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _command),
            child: Row(
              children: [
                if (back) ...[
                  OutlineIconButton(
                    tooltip: context.l10n.commonBack,
                    onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                    icon: Icons.arrow_back_rounded,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                if (badge != null) ...[badge!, const SizedBox(width: AppSpacing.sm)],
                if (inRow) Expanded(child: titleText) else const Spacer(),
                ...actions,
              ],
            ),
          ),
        if (!inRow) ...[
          if (hasRow) const SizedBox(height: AppSpacing.sm),
          _narrowed(width, titleText),
        ],
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          _narrowed(
            width,
            Text(subtitle!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.onSky)),
          ),
        ],
        if (below != null) below!,
      ],
    );
  }

  Widget _narrowed(double width, Widget child) => portrait == null
      ? child
      : Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(width: width, child: child),
        );

  static double _widestWord(
          BuildContext context, String title, TextStyle style, TextScaler scaler) =>
      title
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .map((word) => TextPainter.computeWidth(
            text: TextSpan(text: word, style: DefaultTextStyle.of(context).style.merge(style)),
            textDirection: Directionality.of(context),
            textScaler: scaler,
            maxLines: 1,
          ))
      .fold<double>(0, math.max);

  /// The text grows as far as its longest word stays whole; it is never made
  /// smaller than its own size (or than the phone asks, if it asks for less).
  static TextScaler wordFits(
      BuildContext context, String title, TextStyle style, TextScaler scaler, double width) {
    final widest = _widestWord(context, title, style, scaler);
    if (widest <= width) return scaler;
    final size = style.fontSize!;
    final asked = scaler.scale(size) / size;
    return TextScaler.linear(math.max(math.min(1, asked), asked * width / widest * 0.99));
  }

  /// On two lines at most, no word broken.
  bool _fits(BuildContext context, TextStyle style, TextScaler scaler, double width) {
    if (width <= 0) return false;
    if (_widestWord(context, title, style, scaler) > width) return false;
    final painter = TextPainter(
      text: TextSpan(text: title, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 2,
    )..layout(maxWidth: width);
    final fits = !painter.didExceedMaxLines;
    painter.dispose();
    return fits;
  }
}

/// A page that scrolls as a whole, header included: the sky stays behind the
/// phone's status bar while the rest goes under it.
class IslandPage extends StatelessWidget {
  const IslandPage({
    super.key,
    required this.header,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
        AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxxl),
    this.bottomBar,
  })  : sliver = null,
        pinHeader = false;

  /// The content is a [sliver] (something in it stays in sight while the rest
  /// scrolls); with [pinHeader] the header stays too, unless the screen is low.
  const IslandPage.sliver({
    super.key,
    required this.header,
    required Widget this.sliver,
    this.pinHeader = false,
  })  : child = const SizedBox.shrink(),
        padding = EdgeInsets.zero,
        bottomBar = null;

  final PageHeader header;
  final Widget child;
  final Widget? sliver;
  final bool pinHeader;
  final EdgeInsets padding;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final pinned = pinHeader && MediaQuery.sizeOf(context).height >= 480;
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: bottomBar,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: PageHeader.overlay,
        child: Builder(
          builder: (context) => Column(
            children: [
              ColoredBox(
                color: AppColors.sky,
                child: SizedBox(
                  height: MediaQuery.paddingOf(context).top,
                  width: double.infinity,
                ),
              ),
              if (pinned) SafeArea(top: false, bottom: false, child: header),
              Expanded(
                key: const ValueKey('page-scroll'),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: sliver == null
                      ? SingleChildScrollView(
                          child: SafeArea(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                header,
                                Padding(
                                  padding: padding,
                                  // Without side margins the page is of full-width bands.
                                  child: padding.horizontal == 0
                                      ? child
                                      : ContentWidth(child: child),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SafeArea(
                          bottom: false,
                          child: CustomScrollView(
                            slivers: [
                              if (!pinned) SliverToBoxAdapter(child: header),
                              KeyedSubtree(key: const ValueKey('page-sliver'), child: sliver!),
                              SliverToBoxAdapter(
                                child: SizedBox(height: MediaQuery.paddingOf(context).bottom),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
