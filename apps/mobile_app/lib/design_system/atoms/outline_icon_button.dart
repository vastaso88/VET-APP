import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// Header commands are plain by default. A trailing local action can use the
/// soft Canvas surface; the full petrol remains reserved for the primary CTA.
class OutlineIconButton extends StatelessWidget {
  const OutlineIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.child,
    this.tonal = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Only for what must not look like the others (a deletion); the accent
  /// when null.
  final Color? color;

  /// In place of the plain icon: the icon with a counter on it, a loader.
  final Widget? child;

  /// Soft, secondary backing for selected trailing Canvas actions, never back.
  final bool tonal;

  /// The same look for a command that is not a button of its own (a menu).
  static ButtonStyle get look => IconButton.styleFrom(
        foregroundColor: AppColors.text,
        backgroundColor: Colors.transparent,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        // 40 px visible, 48 px to touch.
        tapTargetSize: MaterialTapTargetSize.padded,
      );

  /// Also used by an existing IconButton whose key/semantics must stay intact.
  static ButtonStyle get tonalLook => look.copyWith(
        backgroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.disabled) ? Colors.transparent : AppColors.secondarySoft),
        foregroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.disabled) ? AppColors.mutedText : AppColors.secondaryStrong),
      );

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? (tonal ? AppColors.secondaryStrong : AppColors.text);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: child ?? Icon(icon),
      color: color,
      style: (tonal ? tonalLook : look).copyWith(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? AppColors.mutedText : color,
        ),
      ),
    );
  }
}
