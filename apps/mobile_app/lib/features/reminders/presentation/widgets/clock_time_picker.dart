import 'package:flutter/material.dart';

/// The time picker, always on the 24-hour clock: reminders show and store
/// "13:30" everywhere, and with the phone's 12-hour clock (AM/PM) the typing
/// field refused 13-23 and 00 (collaudo 22/12). The hour the owner types is the
/// hour the app shows.
Future<TimeOfDay?> showClockTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  String? helpText,
}) {
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    helpText: helpText,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
  );
}
