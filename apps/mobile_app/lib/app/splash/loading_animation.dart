import 'dart:async';

import 'package:flutter/material.dart';

import '../../design_system/tokens/app_text_styles.dart';
import '../../l10n/l10n.dart';
import 'splash_messages.dart';

/// How often the feature teaser under the animation changes.
const splashMessageInterval = Duration(milliseconds: 2500);

/// Small feature teasers that swap every [splashMessageInterval].
class SplashRotatingMessages extends StatefulWidget {
  const SplashRotatingMessages({super.key, this.color});

  final Color? color;

  @override
  State<SplashRotatingMessages> createState() => _SplashRotatingMessagesState();
}

class _SplashRotatingMessagesState extends State<SplashRotatingMessages> {
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(splashMessageInterval, (_) {
      if (mounted) {
        setState(() => _index = (_index + 1) % splashMessagesFor(context.l10n).length);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // Fixed height so long messages don't make the layout jump.
      height: 44,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.25),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: Text(
          splashMessagesFor(context.l10n)[_index],
          key: ValueKey<int>(_index),
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall.copyWith(color: widget.color),
        ),
      ),
    );
  }
}
