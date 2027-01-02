import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the owner said about one dose of a course.
enum DoseAnswer { given, notGiven, unknown, reopened }

/// Whether the account knows of an answer about a dose yet.
enum DosePending {
  /// The first one about it: another phone may have answered in the meantime.
  first,

  /// The owner changed it, knowing what was there.
  change,
}

/// One answer to "Fatto?": which reminder, the date it had then, when and what
/// the owner answered. Of a course, about one dose ([dose]).
class AnsweredOccurrence {
  const AnsweredOccurrence({
    required this.reminderId,
    required this.dueAt,
    required this.at,
    required this.done,
    this.doneOn,
    this.concluded = false,
  })  : dose = null,
        answer = null,
        movedTo = null,
        pending = null;

  /// About the dose planned at [dueAt]; [at] is when it was given.
  const AnsweredOccurrence.dose({
    required this.reminderId,
    required this.dueAt,
    required String this.dose,
    required DoseAnswer this.answer,
    required this.at,
    this.pending,
  })  : done = answer == DoseAnswer.given,
        doneOn = null,
        concluded = false,
        movedTo = null;

  /// Not an answer: that dose is waited for at [movedTo] instead. Only on this phone.
  const AnsweredOccurrence.moved({
    required this.reminderId,
    required this.dueAt,
    required String this.dose,
    required DateTime this.movedTo,
  })  : at = dueAt,
        done = false,
        doneOn = null,
        concluded = false,
        answer = null,
        pending = null;

  final String reminderId;

  /// The due date answered about: a repeating reminder has already moved on.
  final DateTime dueAt;

  /// When it was answered; for a dose, when it was given.
  final DateTime at;

  /// False for "Non fatto".
  final bool done;

  /// The day the owner said it was done, when it was asked; null otherwise.
  final DateTime? doneOn;

  /// «Concludi il ciclo»: about the course, no dose was given.
  final bool concluded;

  /// The time of the dose in its course, "HH:mm"; empty for a course without hours. Null
  /// for what is not a course, and for the answers of before the doses were told apart.
  final String? dose;
  final DoseAnswer? answer;
  final DateTime? movedTo;
  final DosePending? pending;

  /// What was answered about a dose, the older answers included.
  DoseAnswer get kind => answer ?? (done ? DoseAnswer.given : DoseAnswer.notGiven);

  bool isAbout(String id, DateTime planned, String time) =>
      dose == time && reminderId == id && dueAt == planned;

  AnsweredOccurrence get settled => AnsweredOccurrence.dose(
      reminderId: reminderId, dueAt: dueAt, dose: dose!, answer: answer!, at: at);

  static AnsweredOccurrence? fromJson(Map<String, dynamic> item) {
    final id = item['id'] as String;
    final due = DateTime.parse(item['due'] as String);
    final at = DateTime.parse(item['at'] as String);
    final dose = item['dose'] as String?;
    if (dose == null) {
      return AnsweredOccurrence(
        reminderId: id,
        dueAt: due,
        at: at,
        done: item['done'] as bool,
        doneOn: DateTime.tryParse(item['on'] as String? ?? ''),
        concluded: item['end'] == true,
      );
    }
    if (DateTime.tryParse(item['moved'] as String? ?? '') case final moved?) {
      return AnsweredOccurrence.moved(reminderId: id, dueAt: due, dose: dose, movedTo: moved);
    }
    final answer = DoseAnswer.values.asNameMap()[item['answer']];
    if (answer == null) return null;
    return AnsweredOccurrence.dose(
      reminderId: id,
      dueAt: due,
      dose: dose,
      answer: answer,
      at: at,
      pending: DosePending.values.asNameMap()[item['pending']],
    );
  }

  Map<String, Object?> toJson() => {
        'id': reminderId,
        'due': dueAt.toIso8601String(),
        'at': at.toIso8601String(),
        'done': done,
        if (doneOn case final day?) 'on': day.toIso8601String(),
        if (concluded) 'end': true,
        if (dose != null) 'dose': dose,
        if (answer != null) 'answer': answer!.name,
        if (movedTo case final moved?) 'moved': moved.toIso8601String(),
        if (pending != null) 'pending': pending!.name,
      };
}

/// The answers of the last [_kept], on this phone (private storage): a repeating
/// reminder moves to its next date once done and a course does not change with its
/// doses, so nothing else can tell Home and the calendar that they were done. Those about
/// doses are on the account too (CourseDoseService).
/// Emptied at sign-out (bootstrap.dart). Written only by ReminderCompletionService and
/// CourseDoseService.
class ReminderAnswersStore extends ChangeNotifier {
  ReminderAnswersStore._();

  static final ReminderAnswersStore instance = ReminderAnswersStore._();

  @visibleForTesting
  static const storageKey = 'vet_app.reminder_answers';

  /// Since when this phone tells the doses apart.
  @visibleForTesting
  static const askedFromKey = 'vet_app.doses_asked_from';

  static const _kept = Duration(days: 400);

  /// Ten a day, all year: beyond, the oldest go.
  static const _atMost = 4000;

  List<AnsweredOccurrence> _answers = const [];
  Future<void>? _loading;
  bool _loaded = false;

  /// Oldest first; empty until [ensureLoaded] has read the phone.
  List<AnsweredOccurrence> get answers => _answers;

  DateTime? _askedFrom;

  /// The doses of the days before are not asked about (see CourseDoses.askedFrom).
  DateTime? get askedFrom => _askedFrom;

  Future<void> ensureLoaded() async {
    if (!_loaded) await (_loading ??= _load());
  }

  Future<void> _load() async {
    try {
      final phone = await SharedPreferences.getInstance();
      _askedFrom = DateTime.tryParse(phone.getString(askedFromKey) ?? '');
      if (_askedFrom == null) {
        final now = _askedFrom = DateTime.now();
        unawaited(phone.setString(askedFromKey, now.toIso8601String()));
      }
      final raw = phone.getString(storageKey);
      if (raw == null) return;
      _answers = [
        for (final item in jsonDecode(raw) as List<dynamic>)
          if (AnsweredOccurrence.fromJson(item as Map<String, dynamic>) case final answer?) answer,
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

  /// Puts [all] in the place of what was known about the same doses.
  Future<void> putDoses(Iterable<AnsweredOccurrence> all) => _change((before) {
        if (all.isEmpty) return before;
        bool replaced(AnsweredOccurrence one) => all.any((answer) =>
            one.isAbout(answer.reminderId, answer.dueAt, answer.dose!) &&
            (one.movedTo == null) == (answer.movedTo == null));
        return [
          for (final one in before)
            if (one.dose == null || !replaced(one)) one,
          ...all,
        ];
      });

  /// Forgets the answers, or the moves, that [test] accepts.
  Future<void> removeWhere(bool Function(AnsweredOccurrence one) test) => _change((before) {
        final after = [for (final one in before) if (!test(one)) one];
        return after.length == before.length ? before : after;
      });

  /// Takes back the last answer about [reminderId].
  Future<void> removeLast(String reminderId) => _change((before) {
        final last = before.lastIndexWhere((one) => one.reminderId == reminderId);
        return last == -1 ? before : ([...before]..removeAt(last));
      });

  /// Sign-out: complete when nothing is left on the phone.
  Future<void> clear() async {
    await ensureLoaded();
    // The next account starts from the day it signs in.
    final now = _askedFrom = DateTime.now();
    try {
      final phone = await SharedPreferences.getInstance();
      await phone.setString(askedFromKey, now.toIso8601String());
    } catch (_) {
      // Best-effort, like the other small stores on the phone.
    }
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
          jsonEncode([for (final one in after) one.toJson()]),
        );
      }
    } catch (_) {
      // Best-effort, like the other small stores on the phone.
    }
  }

  /// Tests: as a phone that has just started the app.
  @visibleForTesting
  set debugAskedFrom(DateTime? from) => _askedFrom = from;

  @visibleForTesting
  void debugReset() {
    _answers = const [];
    _askedFrom = null;
    _loading = null;
    _loaded = false;
  }
}
