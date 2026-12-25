import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_text_styles.dart';
import '../../l10n/l10n.dart';

/// What the opening screen says, one phrase after the other, in the language of [l10n].
List<String> splashPhrasesFor(AppLocalizations l10n) => [
      l10n.splashMessageUnderstand,
      l10n.splashMessageWalks,
      l10n.splashMessageVet,
      l10n.splashMessageReminders,
      l10n.splashMessageRecords,
      l10n.splashMessageNearby,
      l10n.splashMessageNews,
      l10n.splashMessageProfiles,
      l10n.splashMessageHealthBook,
      l10n.splashMessageDuties,
      l10n.splashMessageVaccines,
      l10n.splashMessageSpecies,
    ];

/// The phrases in turn. The screen lasts a few seconds, enough for two or three:
/// each time it starts from another one, or the rest would never be seen.
class SplashPhrases extends StatefulWidget {
  const SplashPhrases({super.key});

  /// How long each one stays.
  static const interval = Duration(milliseconds: 2500);

  /// Which one comes first, of [count]: by chance. Tests replace it.
  static int Function(int count) firstOf = math.Random().nextInt;

  @override
  State<SplashPhrases> createState() => _SplashPhrasesState();
}

class _SplashPhrasesState extends State<SplashPhrases> {
  late int _index = SplashPhrases.firstOf(splashPhrasesFor(appL10n).length);
  late final Timer _timer = Timer.periodic(SplashPhrases.interval, (_) => setState(() => _index++));

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phrases = splashPhrasesFor(context.l10n);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 400),
      // From the top: a phrase of one line and one of three start at the same height.
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, if (current != null) current],
      ),
      child: Text(
        phrases[_index % phrases.length],
        key: ValueKey(_index),
        textAlign: TextAlign.center,
        style: AppTextStyles.display
            .copyWith(fontSize: 17, height: 1.25, color: AppColors.brandPaper),
      ),
    );
  }
}
