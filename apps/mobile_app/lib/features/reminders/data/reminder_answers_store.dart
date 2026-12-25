import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/date/calendar_days.dart';

/// One answer to "Fatto?": which reminder, the date it had then, when and what
/// the owner answered.
class AnsweredOccurrence {
  const AnsweredOccurrence({
    required this.reminderId,
    required this.dueAt,
    required this.at,
    required this.done,
  });

  final String reminderId;

  /// The due date answered about: a repeating reminder has already moved on.
  final DateTime dueAt;
  final DateTime at;

  /// False for "Non fatto".
  final bool done;
}

/// The answers of today, kept on this phone (private storage): a repeating
/// reminder moves to its next date once done and a course keeps no trace of its
/// single days, so nothing else can tell Home that they were done today. Emptied
/// at sign-out (bootstrap.dart). Written only by ReminderCompletionService.
class ReminderAnswersStore extends ChangeNotifier {
  ReminderAnswersStore._();

  static final ReminderAnswersStore instance = ReminderAnswersStore._();

  @visibleForTesting
  static const storageKey = 'vet_app.reminder_answers';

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
          ),
      ];
      if (_answers.isNotEmpty) notifyListeners();
    } catch (_) {
      // Unreadable: nothing was answered.
    } finally {
      _loaded = true;
    }
  }

  /// Those of earlier days go away on the way.
  Future<void> add(AnsweredOccurrence answer) => _change((before) => [
        for (final one in before)
          if (isSameDay(one.at, answer.at)) one,
        answer,
      ]);

  /// Takes back the last answer about [reminderId].
  Future<void> removeLast(String reminderId) => _change((before) {
        final last = before.lastIndexWhere((one) => one.reminderId == reminderId);
        return last == -1 ? before : ([...before]..removeAt(last));
      });

  /// Sign-out.
  Future<void> clear() => _change((_) => const []);

  Future<void> _change(
      List<AnsweredOccurrence> Function(List<AnsweredOccurrence> before) change) async {
    await ensureLoaded();
    final after = change(_answers);
    if (identical(after, _answers)) return;
    _answers = after;
    notifyListeners();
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
