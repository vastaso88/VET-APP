import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One answer to "Fatto?": which reminder, the date it had then, when and what
/// the owner answered.
class AnsweredOccurrence {
  const AnsweredOccurrence({
    required this.reminderId,
    required this.dueAt,
    required this.at,
    required this.done,
    this.doneOn,
  });

  final String reminderId;

  /// The due date answered about: a repeating reminder has already moved on.
  final DateTime dueAt;

  /// When it was answered; for a day of a course, the day it was about.
  final DateTime at;

  /// False for "Non fatto".
  final bool done;

  /// The day the owner said it was done, when it was asked; null otherwise.
  final DateTime? doneOn;
}

/// The answers of the last [_kept], on this phone (private storage): a repeating
/// reminder moves to its next date once done and a course keeps no trace of its
/// single days, so nothing else can tell Home and the calendar that they were done.
/// Emptied at sign-out (bootstrap.dart). Written only by ReminderCompletionService.
class ReminderAnswersStore extends ChangeNotifier {
  ReminderAnswersStore._();

  static final ReminderAnswersStore instance = ReminderAnswersStore._();

  @visibleForTesting
  static const storageKey = 'vet_app.reminder_answers';

  static const _kept = Duration(days: 400);

  /// Ten a day, all year: beyond, the oldest go.
  static const _atMost = 4000;

  List<AnsweredOccurrence> _answers = const [];
  Future<void>? _loading;
  bool _loaded = false;

  /// Oldest first; empty until [ensureLoaded] has read the phone.
  List<AnsweredOccurrence> get answers => _answers;

  Future<void> ensureLoaded() async {
    if (!_loaded) await (_loading ??= _load());
  }

  Future<void> _load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(storageKey);
      if (raw == null) return;
      _answers = [
        for (final item in jsonDecode(raw) as List<dynamic>)
          AnsweredOccurrence(
            reminderId: (item as Map<String, dynamic>)['id'] as String,
            dueAt: DateTime.parse(item['due'] as String),
            at: DateTime.parse(item['at'] as String),
            done: item['done'] as bool,
            doneOn: DateTime.tryParse(item['on'] as String? ?? ''),
          ),
      ];
      if (_answers.isNotEmpty) notifyListeners();
    } catch (_) {
      // Unreadable: nothing was answered.
    } finally {
      _loaded = true;
    }
  }

  Future<void> add(AnsweredOccurrence answer) => _change((before) {
        final from = answer.at.subtract(_kept);
        final after = [
          for (final one in before)
            if (one.at.isAfter(from)) one,
          answer,
        ];
        return after.length > _atMost ? after.sublist(after.length - _atMost) : after;
      });

  /// Takes back the last answer about [reminderId].
  Future<void> removeLast(String reminderId) => _change((before) {
        final last = before.lastIndexWhere((one) => one.reminderId == reminderId);
        return last == -1 ? before : ([...before]..removeAt(last));
      });

  /// Sign-out: complete when nothing is left on the phone.
  Future<void> clear() async {
    await ensureLoaded();
    if (_answers.isEmpty) return;
    _answers = const [];
    notifyListeners();
    await _write(_answers);
  }

  Future<void> _change(
      List<AnsweredOccurrence> Function(List<AnsweredOccurrence> before) change) async {
    await ensureLoaded();
    final after = change(_answers);
    if (identical(after, _answers)) return;
    _answers = after;
    notifyListeners();
    // The pages do not wait for the phone's storage, busy while it plans the notifications.
    // Two writes keep their order: both start from the same instance of the storage.
    unawaited(_write(after));
  }

  Future<void> _write(List<AnsweredOccurrence> after) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (after.isEmpty) {
        await preferences.remove(storageKey);
      } else {
        await preferences.setString(
          storageKey,
          jsonEncode([
            for (final one in after)
              {
                'id': one.reminderId,
                'due': one.dueAt.toIso8601String(),
                'at': one.at.toIso8601String(),
                'done': one.done,
                if (one.doneOn case final day?) 'on': day.toIso8601String(),
              },
          ]),
        );
      }
    } catch (_) {
      // Best-effort, like the other small stores on the phone.
    }
  }

  /// Tests: as a phone that has just started the app.
  @visibleForTesting
  void debugReset() {
    _answers = const [];
    _loading = null;
    _loaded = false;
  }
}
