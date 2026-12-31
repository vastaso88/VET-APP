import 'package:flutter/material.dart';

import '../../design_system/island/petrol_shore.dart';
import '../../design_system/island/quokka_face.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/pet_loader.dart';
import '../../shared/widgets/quokka_logo.dart';
import 'splash_phrases.dart';

/// The head of the logo: the size and (centred) place of the native splash's
/// (android/.../drawable/splash_icon.xml, that draws the same shapes).
const splashHeadSize = 112.0;

/// The season's shore at the foot, as on the first page; lower on a short phone.
const _shore = 92.0;

/// What the name, the loader and a phrase of three lines take under the head; the
/// phrase grows with the phone's text only where the screen is [_tall].
const _words = 205.0;
const _largerWords = 25.0;
const _tall = 740.0;

/// What is on screen while the app opens: the head, the name, the animal that changes and
/// the phrases. The splash shows it, and the shell keeps it a little longer when the
/// Home has something to prepare first (a birthday).
class OpeningScreen extends StatelessWidget {
  const OpeningScreen({super.key, this.arriving = true});

  /// The words fade in after the native splash; false where they were already there.
  final bool arriving;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandDeep,
      body: SafeArea(
        top: false,
        bottom: false,
        // The head stays exactly where the native splash draws it (centre of
        // the screen, 112 dp), with the holiday's hat, so the hand-over is not
        // seen; the name, the rocking animal and the phrases appear under it.
        child: LayoutBuilder(
          builder: (context, box) {
            final scene = AppColors.scene.scene;
            final under = box.maxHeight / 2 - splashHeadSize / 2 - AppSpacing.md;
            final tall = box.maxHeight >= _tall;
            final room = (under - _words - (tall ? _largerWords : 0)).clamp(0.0, _shore);
            // A few points of it would look like a stain on the edge.
            final shore = room < 40 ? 0.0 : room;
            return Stack(
              children: [
                if (shore > 0)
                  Positioned(left: 0, right: 0, bottom: 0, child: PetrolShore(height: shore)),
                // Where they have room under the phrase.
                if (scene == IslandScene.christmas && shore == _shore) const PetrolFlakes(),
                Center(
                  child: Semantics(
                    label: context.l10n.appTitle,
                    image: true,
                    child: QuokkaFace(
                      hat: QuokkaHat.of(scene),
                      width: QuokkaFace.widthFor(splashHeadSize),
                    ),
                  ),
                ),
                Positioned(
                  top: box.maxHeight - under,
                  left: 0,
                  right: 0,
                  bottom: shore,
                  child: _FadeIn(
                    arriving: arriving,
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                      child: Column(
                        children: [
                          const QuokkaWordmark.onDark(width: 170),
                          const SizedBox(height: AppSpacing.lg),
                          const PetLoader(size: 52),
                          const SizedBox(height: AppSpacing.md),
                          // It is there for three seconds and nothing scrolls: with a very
                          // large text it grows only as far as it fits.
                          MediaQuery.withClampedTextScaling(
                            maxScaleFactor: tall ? 1.3 : 1,
                            child: const SplashPhrases(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Fades its child in shortly after the screen appears, so the head alone is
/// what the native splash hands over and the rest arrives softly. With reduced
/// motion it is simply there.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child, required this.arriving});

  final bool arriving;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!arriving || MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: const Interval(0.3, 1, curve: Curves.easeOut),
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: child,
    );
  }
}
