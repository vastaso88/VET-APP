import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/router/app_router.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/navigation/open_forms.dart';
import '../../pets/data/pet_demo_store.dart';
import '../../pets/domain/pet_models.dart';
import '../application/reminder_completion_service.dart';
import '../data/reminders_repository.dart';
import '../domain/memorial_reminders.dart';
import '../domain/reminder_completion.dart';
import '../domain/reminder_postponement.dart';
import 'widgets/reminder_completion_sheet.dart';
import 'widgets/reminder_postpone_sheet.dart';

/// Asks "Fatto? Registralo nello storico" on its own: for clinical reminders
/// that have just fallen due (when the app opens or comes back) and for the
/// reminder whose notification the owner tapped. One question at a time; each
/// reminder at most once per run, and once more from the moment the owner
/// postponed it to ("Rimanda"). A tapped notification is never dropped: it is
/// asked as soon as the question on screen is answered, and the automatic
/// questions still waiting are left for another time. A form being filled in is
/// not covered by an automatic question: that one waits until the form closes.
class ReminderCompletionPrompter {
  ReminderCompletionPrompter({
    RemindersRepository? repository,
    ReminderCompletionService? service,
    DateTime Function()? now,
    BuildContext? Function()? contextProvider,
    Future<bool> Function(ReminderEntry reminder)? ask,
    Future<List<PetProfile>> Function()? loadPets,
  })  : _repository = repository ?? RemindersRepository(),
        _loadPets = loadPets ?? _allPets,
        _service = service ?? ReminderCompletionService(),
        _now = now ?? DateTime.now,
        _context = contextProvider ?? (() => AppRouter.navigatorKey.currentContext),
        _ask = ask {
    OpenForms.instance.addListener(_formsClosed);
  }

  static final ReminderCompletionPrompter instance = ReminderCompletionPrompter();

  /// Most automatic questions in one go: a phone left for a week must not open
  /// with a queue of sheets.
  static const maxAutoPrompts = 2;

  final RemindersRepository _repository;
  final ReminderCompletionService _service;
  final DateTime Function() _now;
  final BuildContext? Function() _context;
  /// Replaces the real sheet (tests).
  final Future<bool> Function(ReminderEntry reminder)? _ask;

  /// Every pet, those in Ricordi included: their reminders are never asked
  /// about (docs/product/17_ricordi_animali.md §4).
  final Future<List<PetProfile>> Function() _loadPets;

  static Future<List<PetProfile>> _allPets() async {
    await PetDemoStore.instance.ensureHydrated();
    return PetDemoStore.instance.list(includeMemorial: true);
  }

  Future<List<ReminderEntry>> _remindersToAsk() async =>
      remindersOfActivePets(await _repository.loadReminders(), await _loadPets());

  bool get _canAsk => _ask != null || (_context()?.mounted ?? false);

  Future<bool> _askAbout(ReminderEntry reminder) {
    final override = _ask;
    if (override != null) return override(reminder);
    return askToCompleteReminder(_context()!, reminder, service: _service);
  }

  bool _busy = false;

  /// An automatic question found a form open: asked when the form closes.
  bool _waitingForForm = false;

  void _formsClosed() {
    if (!_waitingForForm) return;
    _waitingForForm = false;
    unawaited(checkDue());
  }

  final Set<String> _askedThisRun = {};

  /// The reminder of the last notification tapped and not asked about yet. Only
  /// the last tap counts: two taps while a question is on screen ask one.
  String? _tapped;

  /// One question: this occurrence, postponed this far. Postponing it (again) is a
  /// new question, so it comes back even in the same run.
  static String _questionKey(ReminderEntry reminder, DateTime? postponedUntil) =>
      '${completedRecordId(reminder)}@${postponedUntil?.toIso8601String() ?? ''}';

  Future<void> _postponing = Future<void>.value();

  /// «Tra 1 ora» in the notification of [reminderId]: put off at once, with no
  /// question, as the same choice in "Rimanda" does. The questions of this run
  /// wait for it, or the reminder just put off would be asked about.
  Future<void> postponeOneHour(String reminderId) => _postponing = _postponeOneHour(reminderId);

  Future<void> _postponeOneHour(String reminderId) async {
    try {
      final reminders = await _remindersToAsk();
      final matches = reminders.where((r) => r.id == reminderId && !r.isDone);
      if (matches.isEmpty) return;
      final now = _now();
      final until = postponeMoment(PostponeChoice.oneHour, now);
      await _service.postpone(matches.first, until);
      AppRouter.scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(appL10n.remindersPostponedTo(postponeMomentLabel(until, now)))),
      );
    } catch (_) {
      // The reminder is still in the list, and is asked about as usual.
    }
  }

  /// Asks about the clinical reminders that fell due and were not answered.
  Future<void> checkDue() async {
    await _postponing;
    if (_busy) return;
    _busy = true;
    try {
      final reminders = await _remindersToAsk();
      var asked = 0;
      for (final reminder in reminders) {
        // The owner tapped a notification meanwhile: that one, and no more
        // questions of the owner's choosing.
        if (_tapped != null) break;
        if (asked >= maxAutoPrompts) break;
        final now = _now();
        final postponedUntil = await _service.postponedUntil(reminder);
        final key = _questionKey(reminder, postponedUntil);
        if (_askedThisRun.contains(key)) continue;
        if (!shouldAutoPrompt(reminder, now, snoozedUntil: postponedUntil)) continue;
        if (!_canAsk) break;
        if (OpenForms.instance.any) {
          _waitingForForm = true;
          break;
        }
        _askedThisRun.add(key);
        asked++;
        await _askAbout(reminder);
      }
    } catch (_) {
      // Best-effort: the list still offers "Fatto?" on every reminder.
    }
    try {
      await _askTapped();
    } catch (_) {
      // The reminder is still in the list.
    } finally {
      _busy = false;
    }
  }

  /// The owner tapped the notification of [reminderId]: asks about it, even if
  /// it is not due yet or was postponed (they are looking at it right now).
  /// A question already on screen is answered first, then this one: the tap is
  /// kept, not dropped (a tap that started the app can arrive while the
  /// reminders that fell due are being asked about).
  Future<void> promptFor(String reminderId) async {
    _tapped = reminderId;
    if (_busy) return;
    _busy = true;
    try {
      await _askTapped();
    } catch (_) {
      // The reminder is still in the list.
    } finally {
      _busy = false;
    }
  }

  /// Asks about the tapped reminder, and about the one tapped while that
  /// question was on screen, if any.
  Future<void> _askTapped() async {
    while (_tapped != null) {
      final reminderId = _tapped!;
      _tapped = null;
      // Read again: the answer to the previous question may have changed them.
      final reminders = await _remindersToAsk();
      final matches = reminders.where((r) => r.id == reminderId && !r.isDone);
      if (matches.isEmpty) continue;
      final reminder = matches.first;
      final key = _questionKey(reminder, await _service.postponedUntil(reminder));
      if (!_canAsk) {
        // No screen to ask on yet: kept for the next pass (a newer tap wins).
        _tapped ??= reminderId;
        return;
      }
      _askedThisRun.add(key);
      await _askAbout(reminder);
    }
  }
}
