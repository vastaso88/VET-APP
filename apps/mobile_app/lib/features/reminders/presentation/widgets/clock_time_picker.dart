import 'package:flutter/material.dart';

import '../../../../l10n/date_formats.dart';

/// The time picker on the clock the app shows times on: 24 h, or 12 h with AM/PM
/// where the language and the phone use it (US English). With the phone on 24 h
/// the typing field refused 13-23 and 00 (collaudo 22/12); the picker now agrees
/// with the times written everywhere else ([appUses12HourClock]).
Future<TimeOfDay?> showClockTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  String? helpText,
}) {
  final use24Hour = !appUses12HourClock();
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    helpText: helpText,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24Hour),
      child: child!,
    ),
  );
}
