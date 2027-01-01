import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/island/island_landscape.dart';
import '../../../../design_system/island/quokka_face.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';

class _TutorialSlide {
  const _TutorialSlide({required this.mood, required this.title, required this.description});

  final QuokkaMood mood;
  final String title;
  final String description;
}

List<_TutorialSlide> _slidesFor(AppLocalizations l10n) => [
      _TutorialSlide(
        mood: QuokkaMood.smile,
        title: l10n.firstRunTutorialPetsTitle,
        description: l10n.firstRunTutorialPetsBody,
      ),
      _TutorialSlide(
        mood: QuokkaMood.curious,
        title: l10n.firstRunTutorialAssistantTitle,
        description: l10n.firstRunTutorialAssistantBody,
      ),
      _TutorialSlide(
        mood: QuokkaMood.happy,
        title: l10n.firstRunTutorialRemindersTitle,
        description: l10n.firstRunTutorialRemindersBody,
      ),
    ];

/// Short, skippable walkthrough shown once after signup. Pops when the
/// owner is done (Salta or Inizia sull'ultima slide).
class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key});

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _slidesFor(context.l10n).length - 1) {
      Navigator.of(context).pop();
      return;
    }
    _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final slides = _slidesFor(context.l10n);
    final isLast = _index == slides.length - 1;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: PageHeader.overlay,
        child: Column(
          children: [
            _Island(mood: slides[_index].mood, onSkip: () => Navigator.of(context).pop()),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (value) => setState(() => _index = value),
                children: [for (final slide in slides) _SlideView(slide: slide)],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slides.length; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? AppColors.primary : AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
              ],
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.all(AppSpacing.xl),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(isLast ? context.l10n.firstRunTutorialStart : context.l10n.commonNext),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _TutorialSlide slide;

  @override
  Widget build(BuildContext context) {
    // Scrolls instead of overflowing on a small phone or a large system text scale.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                slide.title,
                style: AppTextStyles.display.copyWith(fontSize: 26),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                slide.description,
                style: AppTextStyles.body,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The quokka in the sea of the season, over the words of every step.
class _Island extends StatelessWidget {
  const _Island({required this.mood, required this.onSkip});

  final QuokkaMood mood;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    // The words come first: large text or a low screen leave less to the picture.
    final text = MediaQuery.textScalerOf(context).scale(16) / 16;
    final height =
        (MediaQuery.sizeOf(context).height * 0.52 / math.max(1, text * 0.87)).clamp(190.0, 442.0);
    final face = math.min(232.0, height * 0.5);
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: IslandLandscape(
              height: height,
              horizon: height * 0.45,
              shoreScale: 0.55,
              // Clear of «Salta», in every language.
              sun: Offset(120, height * 0.27),
              sunRadius: math.min(44, height * 0.1),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Center(
              child: QuokkaFace(
                mood: mood,
                hat: QuokkaHat.of(AppColors.scene.scene),
                width: face,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IslandWave(color: AppColors.background),
          ),
          Align(
            alignment: Alignment.topRight,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: TextButton(
                  onPressed: onSkip,
                  // On the sky's own colour: with large text it comes down to the trees.
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onSky,
                    backgroundColor: AppColors.sky,
                  ),
                  child: Text(context.l10n.commonSkip),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
