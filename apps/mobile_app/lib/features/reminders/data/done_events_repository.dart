import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/auth/current_user.dart';
import '../../../../shared/config/app_runtime_config_loader.dart';
import '../../../shared/date/calendar_days.dart';
import '../../billing/data/plan_access_refusal.dart';
import '../domain/done_event.dart';
import '../domain/reminder_category.dart';
import 'reminder_answers_store.dart';
import 'reminders_repository.dart';

/// What was done, in `pet_done_events` (the owner's rows only, see
/// scripts/setup/pet_done_events.sql). Without Supabase (local tests, demo builds) it lives
/// in memory for the session.
///
/// Until that script has run on the database the table is missing: nothing is then written
/// or read, ticking a reminder works as before, and only saving a note says that it failed.
class DoneEventsRepository {
  DoneEventsRepository({SupabaseClient? client, String? Function()? ownerId})
      : _client = client,
        _ownerId = ownerId ?? (() => CurrentUser.get()?.id);

  /// Bumped after every change, so that the open calendars read again.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  @visibleForTesting
  static const filledKey = 'vet_app.done_events_filled';

  static const _table = 'pet_done_events';
  static const _timeout = Duration(seconds: 12);

  static final Map<String, DoneEvent> _preview = {};

  final SupabaseClient? _client;
  final String? Function() _ownerId;

  /// Those of [petId], or of all the animals; those opened again are included
  /// ([DoneEvent.isDone]). The latest come first: the server answers with a limited number.
  Future<List<DoneEvent>> load({String? petId, DateTime? from}) async {
    final client = _resolveClient();
    if (client == null) {
      return [
        for (final event in _preview.values)
          if ((petId == null || event.petId == petId) &&
              (from == null || !event.dueOn.isBefore(from)))
            event,
      ];
    }
    final ownerId = _ownerId();
    if (ownerId == null) return const [];
    try {
      var query = client.from(_table).select().eq('owner_id', ownerId);
      if (petId != null) query = query.eq('pet_id', petId);
      if (from != null) query = query.gte('due_on', isoDate(from));
      final rows = await query.order('due_on', ascending: false).timeout(_timeout);
      return rows.map(_fromRow).nonNulls.toList();
    } on PostgrestException catch (error) {
      if (_isMissingTable(error)) return const [];
      rethrow;
    }
  }

  /// Notes that [event] was done. A note already on it stays when [event] brings none.
  /// Throws [ReminderSyncException].
  Future<void> record(DoneEvent event) async {
    final client = _resolveClient();
    if (client == null) {
      final before = _preview[event.id];
      _preview[event.id] =
          event.notes.isEmpty && before != null ? event.copyWith(notes: before.notes) : event;
      changes.value++;
      return;
    }
    try {
      await client.from(_table).upsert(_toRow(event)).timeout(_timeout);
    } on PostgrestException catch (error) {
      if (_isMissingTable(error)) return;
      throw _failure(error, appL10n.remindersSyncErrorBody);
    } catch (error) {
      throw _failure(error, appL10n.remindersSyncErrorBody);
    }
    changes.value++;
  }

  /// Writes, changes or (empty) takes away the note of [event], which stays done.
  /// Throws [ReminderSyncException].
  Future<void> saveNotes(DoneEvent event, String notes) async {
    final noted = event.copyWith(notes: notes.trim());
    final client = _resolveClient();
    if (client == null) {
      _preview[event.id] = noted;
      changes.value++;
      return;
    }
    try {
      await client
          .from(_table)
          .upsert({..._toRow(noted), 'notes': noted.notes.isEmpty ? null : noted.notes})
          .timeout(_timeout);
    } catch (error) {
      throw _failure(error, appL10n.remindersNoteSaveFailed);
    }
    changes.value++;
  }

  /// [id] is to be done again: it leaves the calendar. With a note it stays hidden, so
  /// that what the owner wrote is there when it is done again; [forGood] takes it away
  /// («Annulla» on an answer just given).
  Future<void> takeBack(String id, {bool forGood = false}) async {
    final client = _resolveClient();
    if (client == null) {
      final event = _preview[id];
      if (event == null) return;
      if (forGood || event.notes.isEmpty) {
        _preview.remove(id);
      } else {
        _preview[id] = DoneEvent(
          id: event.id,
          petId: event.petId,
          reminderId: event.reminderId,
          title: event.title,
          kind: event.kind,
          category: event.category,
          dueOn: event.dueOn,
          notes: event.notes,
        );
      }
      changes.value++;
      return;
    }
    try {
      if (forGood) {
        await client.from(_table).delete().eq('id', id).timeout(_timeout);
      } else {
        await client.from(_table).delete().eq('id', id).isFilter('notes', null).timeout(_timeout);
        await client.from(_table).update({'done_at': null}).eq('id', id).timeout(_timeout);
      }
    } on PostgrestException catch (error) {
      if (_isMissingTable(error)) return;
      throw _failure(error, appL10n.remindersSyncErrorBody);
    } catch (error) {
      throw _failure(error, appL10n.remindersSyncErrorBody);
    }
    changes.value++;
  }

  /// Puts on the account, once, the activities already ticked on this phone before the
  /// account kept them. Best-effort: what fails is tried again the next time.
  Future<void> fillOnce(Iterable<DoneEvent> events) async {
    final client = _resolveClient();
    final ownerId = _ownerId();
    if (client == null || ownerId == null) return;
    try {
      final phone = await SharedPreferences.getInstance();
      if (phone.getString(filledKey) == ownerId) return;
      // One for each id: a single command cannot write the same row twice.
      final rows = {for (final event in events) event.id: _toRow(event)}.values.toList();
      if (rows.isEmpty) {
        // Nothing to bring, but only once the table is there.
        await client.from(_table).select('id').limit(1).timeout(_timeout);
      } else {
        await client.from(_table).upsert(rows, ignoreDuplicates: true).timeout(_timeout);
      }
      await phone.setString(filledKey, ownerId);
      if (rows.isNotEmpty) changes.value++;
    } catch (_) {
      // Not there yet, no network, or no plan: the calendar shows what the phone knows.
    }
  }

  /// Sign-out: nothing of the previous account stays.
  static Future<void> clear() async {
    _preview.clear();
    try {
      await (await SharedPreferences.getInstance()).remove(filledKey);
    } catch (_) {
      // Best-effort, like the other small stores on the phone.
    }
  }

  /// `notes` only when there is one: left out, the one on the server stays.
  Map<String, Object?> _toRow(DoneEvent event) => {
        'id': event.id,
        'owner_id': _ownerId(),
        'pet_id': event.petId,
        'reminder_id': event.reminderId,
        'title': event.title.length > 300 ? event.title.substring(0, 300) : event.title,
        'kind': switch (event.answer) {
          DoseAnswer.notGiven => _notGiven,
          DoseAnswer.unknown => _unknown,
          _ => event.kind.name,
        },
        'category': event.category?.key,
        'due_on': isoDate(event.dueOn),
        'done_at': event.doneAt?.toUtc().toIso8601String(),
        if (event.notes.isNotEmpty) 'notes': event.notes,
      };

  /// The kinds of the doses that were not given, which an older version of the app does
  /// not show.
  static const _notGiven = 'course_not_given', _unknown = 'course_unknown';

  static final _doseTime = RegExp(r'-\d{8}-(\d{2})(\d{2})$');

  static DoneEvent? _fromRow(Map<String, dynamic> row) {
    final due = DateTime.tryParse(row['due_on'].toString());
    if (due == null) return null;
    final time = _doseTime.firstMatch(row['id'].toString());
    final answer = switch (row['kind']) {
      _notGiven => DoseAnswer.notGiven,
      _unknown => DoseAnswer.unknown,
      'course' => row['done_at'] == null ? DoseAnswer.reopened : DoseAnswer.given,
      _ => null,
    };
    return DoneEvent(
      id: row['id'].toString(),
      petId: row['pet_id'].toString(),
      reminderId: row['reminder_id'].toString(),
      title: (row['title'] ?? '').toString(),
      kind: answer != null
          ? EventKind.course
          : EventKind.values.asNameMap()[row['kind']] ?? EventKind.spot,
      category: ReminderCategory.tryFromKey(row['category']),
      dueOn: DateTime(due.year, due.month, due.day),
      doneAt: DateTime.tryParse(row['done_at'].toString())?.toLocal(),
      notes: (row['notes'] ?? '').toString(),
      answer: answer,
      dose: answer == null ? null : (time == null ? '' : '${time.group(1)}:${time.group(2)}'),
    );
  }

  static bool _isMissingTable(PostgrestException error) =>
      error.code == '42P01' || error.code == 'PGRST205';

  static ReminderSyncException _failure(Object error, String message) {
    final plan = handlePlanRefusal(error);
    return ReminderSyncException(plan?.message ?? message,
        refused: plan != null || (error is PostgrestException && isRefusal(error.code)));
  }

  /// Whether the database said no to this row, now and the next time: not allowed, or not
  /// valid. A server that is down or a session to renew is not a no.
  @visibleForTesting
  static bool isRefusal(String? code) =>
      code == '42501' || RegExp(r'^2[23]\w{3}$').hasMatch(code ?? '');

  SupabaseClient? _resolveClient() {
    if (_client != null) return _client;
    if (!const AppRuntimeConfigLoader().load().hasSupabaseCredentials) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
