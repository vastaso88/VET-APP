import 'package:flutter/material.dart';

/// Validates [form]; with errors, scrolls to the highest one on the page, so the
/// button at the bottom never seems to do nothing. True when all is well.
bool validateAndReveal(FormState form) {
  final invalid = form.validateGranularly();
  if (invalid.isEmpty) return true;
  final first = invalid.reduce((a, b) => _topOf(a.context) <= _topOf(b.context) ? a : b);
  revealAfterFrame(() => first.mounted ? first.context : null);
  return false;
}

/// Scrolls to the widget of [context] once the message just shown is laid out.
void revealAfterFrame(BuildContext? Function() context) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final target = context();
    if (target == null || !target.mounted) return;
    Scrollable.ensureVisible(
      target,
      // Room above for the field's title.
      alignment: 0.15,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  });
}

double _topOf(BuildContext context) {
  final box = context.findRenderObject();
  return box is RenderBox && box.attached ? box.localToGlobal(Offset.zero).dy : double.infinity;
}
