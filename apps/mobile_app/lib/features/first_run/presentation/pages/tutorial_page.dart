import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../shared/widgets/quokka_logo.dart';
import '../../../../design_system/atoms/animal_figure.dart';
import '../../../../design_system/canvas/canvas_portrait.dart';

class _TutorialSlide {
  const _TutorialSlide({required this.icon, required this.title, required this.description});

  final IconData icon;
  final String title;
  final String description;
}

List<_TutorialSlide> _slidesFor(AppLocalizations l10n) => [
      _TutorialSlide(
        icon: Icons.pets_rounded,
        title: l10n.firstRunTutorialPetsTitle,
        description: l10n.firstRunTutorialPetsBody,
      ),
      _TutorialSlide(
        icon: Icons.chat_bubble_outline_rounded,
        title: l10n.firstRunTutorialAssistantTitle,
        description: l10n.firstRunTutorialAssistantBody,
      ),
      _TutorialSlide(
        icon: Icons.event_available_outlined,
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
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.sm),
              child: Row(children: [
                const QuokkaHeadRound(size: 48),
                const Spacer(),
                TextButton(onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.l10n.commonSkip)),
              ]),
            ),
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
                    width: 22,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? AppColors.primary : AppColors.secondaryMid,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 18, AppSpacing.page, 24),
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 190,
                decoration: BoxDecoration(color: AppColors.secondarySoft,
                  borderRadius: BorderRadius.circular(24)),
                alignment: Alignment.center,
                child: switch (slide.icon) {
                  Icons.pets_rounded => const CanvasPortrait(figure: AnimalFigure.cat, size: 150),
                  Icons.chat_bubble_outline_rounded => const CanvasArtwork(CanvasArt.chat, size: 150),
                  _ => const CanvasArtwork(CanvasArt.calendar, size: 150),
                },
              ),
              const SizedBox(height: 24),
              Text(slide.title, style: AppTextStyles.display.copyWith(fontSize: 33)),
              const SizedBox(height: 14),
              Text(slide.description, style: AppTextStyles.body),
            ],
          ),
        ),
      ),
    );
  }
}
