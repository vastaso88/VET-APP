import '../../billing/data/plan_access_refusal.dart';
import '../../../shared/date/calendar_days.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/auth/current_user.dart';
import '../../../../shared/cache/owner_json_cache.dart';
import '../../../../shared/config/app_runtime_config_loader.dart';
import '../../pets/data/pet_demo_store.dart';
import '../domain/memorial_reminders.dart';
import '../domain/reminder_category.dart';

enum EventKind { spot, recurring, course }

enum IntervalUnit { days, months }

/// How a recurring reminder's series ends — open-ended by default, or
/// bounded by a total occurrence count or a final date.
enum RecurrenceEnd { never, afterOccurrences, onDate }

class ReminderEntry {
  const ReminderEntry({
    required this.id,
    required this.petName,
    this.petId,
    required this.title,
    required this.kind,
    required this.dueAt,
    this.allDay,
    this.note = '',
    this.intervalUnit,
    this.intervalValue,
    this.recurrenceEnd,
    this.occurrenceCount,
    this.recurrenceEndDate,
    this.courseDurationDays,
    this.anchorDay,
    this.doseTimes = const [],
    this.isDone = false,
    this.category,
    this.subtype,
  });

  final String id;
  final String petName;

  /// The pet's id (`reminders.pet_id`), known for reminders read from the
  /// server and set by the form when one is created for a pet; null only when
  /// the creator did not know it (then the name stands in). Lets the pet's
  /// tab, the list filter and Ricordi tell two pets with the same name apart
  /// (see reminderIsOfPet and memorial_reminders.dart).
  final String? petId;
  final String title;
  final EventKind kind;

  /// Next occurrence for spot/recurring, start date for course.
  final DateTime dueAt;

  /// Whether the owner gave no time (`reminders.all_day`); [dueAt] is then that
  /// day at midnight. Null for one saved before the field existed: read
  /// [isAllDay], which settles it.
  final bool? allDay;
  final String note;

  /// Recurring only.
  final IntervalUnit? intervalUnit;
  final int? intervalValue;

  /// Recurring only — defaults to [RecurrenceEnd.never] when null.
  final RecurrenceEnd? recurrenceEnd;

  /// Recurring only, when [recurrenceEnd] is [RecurrenceEnd.afterOccurrences].
  final int? occurrenceCount;

  /// Recurring only, when [recurrenceEnd] is [RecurrenceEnd.onDate].
  final DateTime? recurrenceEndDate;

  /// Course only.
  final int? courseDurationDays;

  /// Monthly recurring only: the day of the month the series started on when
  /// it is the 29th-31st, so a short month does not move it for good (31 Jan,
  /// 28 Feb, 31 Mar). Null = the day of [dueAt].
  final int? anchorDay;

  /// Course only: the daily dose times as "HH:mm" (e.g. 08:00 and 20:00),
  /// each one a phone notification on every day of the course. Empty means
  /// one notification a day at [dueAt]'s time.
  final List<String> doseTimes;

  final bool isDone;

  /// What the reminder is about; null on one saved before categories existed
  /// (see [effectiveCategory]).
  final ReminderCategory? category;

  /// The finer type of a clinical category (a record category's subtype key).
  final String? subtype;

  /// «Tutto il giorno»: no time to show anywhere. Without the field, midnight
  /// says it (what a reminder without a time has always been saved with).
  bool get isAllDay => allDay ?? (dueAt.hour == 0 && dueAt.minute == 0);

  /// The saved category, or a prudent guess from the title for older reminders.
  ReminderCategory get effectiveCategory =>
      category ?? legacyReminderCategory(title: title, kind: kind);

  ReminderEntry copyWith({
    bool? isDone,
    DateTime? dueAt,
    int? occurrenceCount,
    int? courseDurationDays,
    ReminderCategory? category,
    String? subtype,
    bool clearSubtype = false,
  }) {
    return ReminderEntry(
      id: id,
      petName: petName,
      petId: petId,
      title: title,
      kind: kind,
      dueAt: dueAt ?? this.dueAt,
      allDay: allDay,
      note: note,
      intervalUnit: intervalUnit,
      intervalValue: intervalValue,
      recurrenceEnd: recurrenceEnd,
      occurrenceCount: occurrenceCount ?? this.occurrenceCount,
      recurrenceEndDate: recurrenceEndDate,
      courseDurationDays: courseDurationDays ?? this.courseDurationDays,
      anchorDay: anchorDay,
      doseTimes: doseTimes,
      isDone: isDone ?? this.isDone,
      category: category ?? this.category,
      subtype: clearSubtype ? null : subtype ?? this.subtype,
    );
  }
}

/// Writes [row] with its optional columns and, when the database answers
/// «column missing» (42703 / PGRST204: the SQL was not run yet), tries again
/// without the ones it named (or, when it names none, the newest first: all
/// day, monthly anchor day, category), so the reminder is saved rather than
/// lost. Any other error goes up. Only a missing column is retried, never a
/// refusal.
@visibleForTesting
Future<void> upsertWithColumnFallback(
  Future<void> Function(Map<String, Object?> values) upsert, {
  required Map<String, Object?> row,
  required Map<String, Object?> categoryColumns,
  required Map<String, Object?> anchorColumns,
  Map<String, Object?> allDayColumns = const {},
}) async {
  final optional = [
    for (final columns in [allDayColumns, anchorColumns, categoryColumns])
      if (columns.isNotEmpty) columns,
  ];
  while (true) {
    try {
      await upsert({...row, for (final columns in optional) ...columns});
      return;
    } on PostgrestException catch (error) {
      final missingColumn = error.code == '42703' || error.code == 'PGRST204';
      if (!missingColumn || optional.isEmpty) rethrow;
      final named = optional.indexWhere((columns) =>
          columns.keys.any((name) => RegExp('\\b$name\\b').hasMatch(error.message)));
      optional.removeAt(named == -1 ? 0 : named);
    }
  }
}

/// `reminders.due_at` of [reminder]: its wall-clock time with no offset, or the
/// day at midnight when it has no time. Written from the day's own fields: where
/// the clocks change at midnight, that local time does not exist.
String _dueAtColumn(ReminderEntry reminder) => reminder.isAllDay
    ? '${isoDate(reminder.dueAt)}T00:00:00.000'
    : reminder.dueAt.toIso8601String();

class RemindersRepository {
  RemindersRepository({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  /// Session-lifetime local store. Starts empty: `_seedReminders` are added
  /// only in offline/demo preview (no Supabase client), so a real account
  /// never sees Moka/Oliver/Rex's demo activities — not even while hydration
  /// is pending or after it failed. With a client, [ensureHydrated] fills
  /// this with the owner's real reminders.
  static List<ReminderEntry> _localReminders = <ReminderEntry>[];
  static bool _seedsAdded = false;

  /// Owner id this store's contents were hydrated for — see
  /// PetDemoStore.ensureHydrated for the same no-op-on-repeat rationale.
  static String? _hydratedOwnerId;

  /// Owner whose saved copy [restoreFromCache] put in [_localReminders].
  static String? _restoredOwnerId;

  /// Ticks on every mutation (save/delete) and every completed hydration,
  /// so any screen showing reminders — the list, a pet's tab, Home's
  /// calendar — can rebuild itself the moment the shared data changes,
  /// instead of each keeping its own one-shot Future that only a manual
  /// "did you just come back from that screen?" reload ever refreshes.
  /// Screens that stay alive under the bottom-nav IndexedStack (Home,
  /// Attività) never get that manual-reload trigger on their own, which is
  /// why Home's calendar previously never picked up a reminder created
  /// elsewhere.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static Future<void>? _hydrating;

  static const _cache = OwnerJsonCache('reminders');

  /// Shows the reminders saved by the last run at once (no network); the next
  /// [ensureHydrated] refreshes them from the server. Does nothing when the
  /// store already holds data or no owner is signed in.
  Future<void> restoreFromCache() async {
    final ownerId = CurrentUser.get()?.id;
    if (ownerId == null || _localReminders.isNotEmpty || _hydratedOwnerId == ownerId) return;
    final rows = await _cache.read(ownerId);
    // Re-check: the server answer may have landed while the disk was read.
    if (rows == null || _localReminders.isNotEmpty || _hydratedOwnerId == ownerId) return;
    final cached = <ReminderEntry>[];
    for (final row in rows) {
      final item = _parseRow(row);
      if (item != null) cached.add(item);
    }
    if (cached.isEmpty) return;
    _localReminders = cached;
    _restoredOwnerId = ownerId;
    changes.value++;
  }

  Future<void> ensureHydrated() {
    final ownerId = CurrentUser.get()?.id;
    if (ownerId == null || ownerId == _hydratedOwnerId) {
      return Future<void>.value();
    }
    // Concurrent callers (splash preload, Home calendar, list page...) share
    // one in-flight query instead of each issuing their own.
    return _hydrating ??= _hydrate(ownerId).whenComplete(() => _hydrating = null);
  }

  Future<void> _hydrate(String ownerId) async {
    final client = _resolveClient();
    if (client == null) {
      return;
    }

    _touchedMeanwhile.clear();
    try {
      final response = await client
          .from('reminders')
          .select('*')
          .eq('owner_id', ownerId)
          .timeout(const Duration(seconds: 12));
      final rows = response as List<dynamic>;
      final loaded = <ReminderEntry>[];
      for (final row in rows) {
        final entry = _parseRow(row as Map<String, dynamic>);
        if (entry != null) {
          loaded.add(entry);
        }
      }
      // Signed out while the server was answering: these are no longer anybody's.
      if (CurrentUser.get()?.id != ownerId) return;
      // What was changed since the question, or is still on its way to the server: this
      // answer may be older than it, even when the change has been accepted meanwhile.
      final newer = {
        ..._touchedMeanwhile,
        for (final (:owner, :change) in _onTheirWay.values)
          if (owner == ownerId) change.id,
      };
      for (final id in newer) {
        final here = _localReminders.where((r) => r.id == id).firstOrNull;
        final index = loaded.indexWhere((r) => r.id == id);
        if (here == null) {
          if (index != -1) loaded.removeAt(index);
        } else {
          index == -1 ? loaded.insert(0, here) : loaded[index] = here;
        }
      }
      _localReminders = loaded;
      _hydratedOwnerId = ownerId;
      changes.value++;
      _keepCopy(ownerId);
    } catch (_) {
      // Leave current contents in place; retried next call since
      // _hydratedOwnerId wasn't set.
    }
  }

  Future<List<ReminderEntry>> loadReminders() async {
    final ownerId = CurrentUser.get()?.id;
    if (ownerId != null && ownerId == _restoredOwnerId && ownerId != _hydratedOwnerId) {
      // The copy saved by the last run is already on screen-ready: answer with
      // it now and refresh behind it (hydration ticks [changes] when it lands).
      // Waiting for the server here kept Home's calendar on its skeleton for as
      // long as the connection took (performance pass, 2026-11-16).
      unawaited(ensureHydrated());
    } else {
      await ensureHydrated();
    }
    _addSeedsWithoutClient();
    return List<ReminderEntry>.unmodifiable(_localReminders);
  }

  /// [loadReminders] without those of pets in Ricordi: what Home, the
  /// calendar and the reminders list show (docs/product/17_ricordi_animali.md
  /// §4). Nothing is deleted: bringing the pet back shows them again.
  ///
  /// Throws a [ReminderSyncException] when the server could not be reached and
  /// there is no copy kept from an earlier run either: an empty answer there
  /// would read as «nothing to do» (collaudo 22/12) when it is «could not read».
  Future<List<ReminderEntry>> loadActiveReminders() async {
    final reminders = await loadReminders();
    final ownerId = CurrentUser.get()?.id;
    if (ownerId != null &&
        _resolveClient() != null &&
        ownerId != _hydratedOwnerId &&
        ownerId != _restoredOwnerId &&
        reminders.isEmpty) {
      throw ReminderSyncException(appL10n.remindersSyncErrorBody);
    }
    return remindersOfActivePets(reminders, PetDemoStore.instance.list(includeMemorial: true));
  }

  void _addSeedsWithoutClient() {
    if (_seedsAdded || _resolveClient() != null) {
      return;
    }
    _seedsAdded = true;
    _localReminders.addAll(_seedReminders);
  }

  /// The ids changed or deleted here since the server was last asked for all of them.
  static final Set<String> _touchedMeanwhile = {};

  /// The copy the next run starts from follows every change: written only when the server
  /// was read, it brought back as «to do», with their red mark, activities done long before
  /// (owner, 30 Dec). Nobody waits for it; two writes keep their order.
  static void _keepCopy(String? ownerId) {
    // Before anything was read, the list is not the owner's: the copy stays as it is.
    if (ownerId == null || (ownerId != _hydratedOwnerId && ownerId != _restoredOwnerId)) return;
    unawaited(_cache.write(ownerId, [
      for (final reminder in _localReminders) _rowOf(reminder, ownerId, reminder.petId),
    ]));
  }

  /// A reminder as a row of `reminders`, without the columns some databases lack.
  static Map<String, Object?> _coreRowOf(ReminderEntry reminder, String ownerId, String? petId) => {
        'id': reminder.id,
        'owner_id': ownerId,
        'pet_id': petId,
        'pet_name': reminder.petName,
        'title': reminder.title,
        'due_date': isoDate(reminder.dueAt),
        'notes': reminder.note,
        'kind': reminder.kind.name,
        'due_at': _dueAtColumn(reminder),
        'interval_unit': reminder.intervalUnit?.name,
        'interval_value': reminder.intervalValue,
        'recurrence_end': reminder.recurrenceEnd?.name,
        'occurrence_count': reminder.occurrenceCount,
        'recurrence_end_date': reminder.recurrenceEndDate?.toIso8601String(),
        'course_duration_days': reminder.courseDurationDays,
        'is_done': reminder.isDone,
        // Only sent when set, so reminders without dose times keep saving on a
        // database where scripts/setup/supabase_schema.sql's dose_times column
        // hasn't been added yet.
        if (reminder.doseTimes.isNotEmpty) 'dose_times': reminder.doseTimes,
      };

  static Map<String, Object?> _categoryColumnsOf(ReminderEntry reminder) => {
        if (reminder.category != null) 'category': reminder.category!.key,
        if (reminder.subtype != null) 'subtype': reminder.subtype,
      };

  static Map<String, Object?> _anchorColumnsOf(ReminderEntry reminder) =>
      {if (reminder.anchorDay != null) 'interval_anchor_day': reminder.anchorDay};

  static Map<String, Object?> _allDayColumnsOf(ReminderEntry reminder) =>
      {if (reminder.allDay != null) 'all_day': reminder.allDay};

  static Map<String, dynamic> _rowOf(ReminderEntry reminder, String ownerId, String? petId) => {
        ..._coreRowOf(reminder, ownerId, petId),
        ..._categoryColumnsOf(reminder),
        ..._anchorColumnsOf(reminder),
        ..._allDayColumnsOf(reminder),
      };

  /// What the owner already sees and the server does not have yet, by reminder id.
  static final Map<String, ({String? owner, ReminderEntry change})> _onTheirWay = {};

  /// The last write of each reminder: the next one waits for it, or the slower of
  /// two would win.
  static final Map<String, Future<void>> _writes = {};

  /// Applies the change locally at once, so lists and the calendar update
  /// before the server answers. If the server refuses it, the previous state
  /// comes back and a [ReminderSyncException] says so.
  ///
  /// [first] is written before the reminder (the entry of the medical record of a
  /// «Fatto»): its failure too puts the previous state back, and goes up as it is.
  Future<void> saveReminder(ReminderEntry reminder, {Future<void> Function()? first}) async {
    final index = _localReminders.indexWhere((r) => r.id == reminder.id);
    final previous = index == -1 ? null : _localReminders[index];
    if (index == -1) {
      _localReminders.insert(0, reminder);
    } else {
      _localReminders[index] = reminder;
    }
    _touchedMeanwhile.add(reminder.id);
    changes.value++;

    final owner = CurrentUser.get()?.id;
    _keepCopy(owner);
    _onTheirWay[reminder.id] = (owner: owner, change: reminder);
    final before = _writes[reminder.id];
    final done = Completer<void>();
    _writes[reminder.id] = done.future;
    try {
      if (before != null) await before;
      if (first != null) await first();
      await _write(reminder, owner);
    } catch (_) {
      _restore(reminder, previous);
      rethrow;
    } finally {
      if (identical(_onTheirWay[reminder.id]?.change, reminder)) _onTheirWay.remove(reminder.id);
      if (identical(_writes[reminder.id], done.future)) _writes.remove(reminder.id);
      done.complete();
    }
  }

  /// Nothing is written when [ownerId], whose change it is, has signed out meanwhile.
  Future<void> _write(ReminderEntry reminder, String? ownerId) async {
    final client = _resolveClient();
    if (client == null || ownerId == null || CurrentUser.get()?.id != ownerId) {
      return;
    }

    // reminders.pet_id is a required FK to pet_profiles: a reminder whose pet
    // isn't on the server can't be written, so it is refused, not hidden.
    await PetDemoStore.instance.ensureHydrated();
    final petId = reminder.petId ?? PetDemoStore.instance.byName(reminder.petName)?.id;
    try {
      if (petId == null) {
        throw ReminderSyncException(appL10n.remindersErrorPetNotSynced);
      }
      await upsertWithColumnFallback(
        (values) async => await client.from('reminders').upsert(values),
        row: _coreRowOf(reminder, ownerId, petId),
        categoryColumns: _categoryColumnsOf(reminder),
        anchorColumns: _anchorColumnsOf(reminder),
        allDayColumns: _allDayColumnsOf(reminder),
      );
    } catch (error) {
      if (error is ReminderSyncException) rethrow;
      final refusal = handlePlanRefusal(error);
      throw ReminderSyncException(refusal?.message ?? appL10n.remindersErrorSaveFailed);
    }
  }

  /// Removes the reminder at once; if the server refuses, it comes back.
  Future<void> deleteReminder(String id) async {
    final index = _localReminders.indexWhere((r) => r.id == id);
    final previous = index == -1 ? null : _localReminders[index];
    _localReminders.removeWhere((r) => r.id == id);
    _onTheirWay.remove(id);
    _touchedMeanwhile.add(id);
    changes.value++;
    final owner = CurrentUser.get()?.id;
    _keepCopy(owner);

    final client = _resolveClient();
    if (client == null) {
      return;
    }
    // A change still being written would bring it back.
    await _writes[id];

    try {
      await client.from('reminders').delete().eq('id', id);
    } catch (_) {
      if (previous != null) {
        _localReminders.insert(index.clamp(0, _localReminders.length), previous);
      }
      changes.value++;
      _keepCopy(owner);
      throw ReminderSyncException(appL10n.remindersErrorDeleteFailed);
    }
  }

  /// [refused] is not the reminder any more; what was changed after it stays.
  void _restore(ReminderEntry refused, ReminderEntry? previous) {
    final index = _localReminders.indexWhere((r) => identical(r, refused));
    if (index == -1) return;
    previous == null ? _localReminders.removeAt(index) : _localReminders[index] = previous;
    // It is as it was: what the server says about it is as good as the copy here.
    _touchedMeanwhile.remove(refused.id);
    changes.value++;
    _keepCopy(CurrentUser.get()?.id);
  }

  /// Defensive parsing: `kind` and `due_at` are now required fields, so a
  /// row missing or with an unparsable value for either is skipped rather
  /// than risking a crash or a fabricated default.
  ReminderEntry? _parseRow(Map<String, dynamic> row) {
    final storedDueAt = DateTime.tryParse((row['due_at'] ?? '').toString());
    final dueAt = _wallClock(storedDueAt);
    final kind = _kindFromName(row['kind'] as String?);
    if (dueAt == null || kind == null) {
      return null;
    }

    return ReminderEntry(
      id: (row['id'] ?? '').toString(),
      petName: (row['pet_name'] ?? '').toString(),
      petId: (row['pet_id'] as String?)?.isNotEmpty == true ? row['pet_id'] as String : null,
      title: (row['title'] ?? appL10n.remindersTitle).toString(),
      kind: kind,
      dueAt: dueAt,
      allDay: _allDay(row['all_day'], storedDueAt!),
      note: (row['notes'] ?? '').toString(),
      intervalUnit: _unitFromName(row['interval_unit'] as String?),
      intervalValue: row['interval_value'] as int?,
      recurrenceEnd: _recurrenceEndFromName(row['recurrence_end'] as String?),
      occurrenceCount: row['occurrence_count'] as int?,
      recurrenceEndDate:
          _wallClock(DateTime.tryParse((row['recurrence_end_date'] ?? '').toString())),
      courseDurationDays: row['course_duration_days'] as int?,
      anchorDay: row['interval_anchor_day'] as int?,
      doseTimes: [
        for (final time in (row['dose_times'] as List<dynamic>?) ?? const [])
          time.toString(),
      ],
      isDone: row['is_done'] as bool? ?? false,
      category: ReminderCategory.tryFromKey(row['category']),
      subtype: row['subtype'] as String?,
    );
  }

  /// `all_day` as saved, or read from midnight when there is none. An app older
  /// than the column can give a time to an all-day reminder without touching the
  /// flag: the time wins then. Settled on the stored time, not on the phone's:
  /// where the clocks change at midnight that hour does not exist.
  static bool? _allDay(Object? saved, DateTime storedDueAt) {
    final midnight = storedDueAt.hour == 0 && storedDueAt.minute == 0;
    if (saved is bool) return saved && midnight;
    return midnight ? true : null;
  }

  /// [saveReminder] writes the local wall-clock time with no offset, which
  /// the timestamptz column stores as if it were UTC, so it comes back as
  /// e.g. "09:00+00:00". Reading those fields back as local time returns the
  /// 09:00 the owner picked (instead of 11:00 in Italian summer time) and
  /// keeps every row saved before this the same.
  static DateTime? _wallClock(DateTime? value) {
    if (value == null || !value.isUtc) return value;
    return DateTime(value.year, value.month, value.day, value.hour, value.minute, value.second);
  }

  static EventKind? _kindFromName(String? name) {
    for (final kind in EventKind.values) {
      if (kind.name == name) return kind;
    }
    return null;
  }

  static IntervalUnit? _unitFromName(String? name) {
    for (final unit in IntervalUnit.values) {
      if (unit.name == name) return unit;
    }
    return null;
  }

  static RecurrenceEnd? _recurrenceEndFromName(String? name) {
    for (final end in RecurrenceEnd.values) {
      if (end.name == name) return end;
    }
    return null;
  }

  SupabaseClient? _resolveClient() {
    if (_client != null) {
      return _client;
    }

    final config = const AppRuntimeConfigLoader().load();
    if (!config.hasSupabaseCredentials) {
      return null;
    }

    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static final List<ReminderEntry> _seedReminders = [
    ReminderEntry(
      id: 'moka-antiparassitario',
      petName: 'Moka',
      title: 'Antiparassitario di Moka',
      kind: EventKind.recurring,
      dueAt: DateTime.now().add(const Duration(days: 3)),
      intervalUnit: IntervalUnit.days,
      intervalValue: 30,
      recurrenceEnd: RecurrenceEnd.afterOccurrences,
      occurrenceCount: 6,
      note: 'Notifica già pronta per Francesco e collegata al profilo di Moka.',
    ),
    ReminderEntry(
      id: 'moka-richiamo-vaccinale',
      petName: 'Moka',
      title: 'Richiamo vaccinale di Moka',
      kind: EventKind.recurring,
      dueAt: DateTime.now().add(const Duration(days: 12)),
      intervalUnit: IntervalUnit.months,
      intervalValue: 12,
      recurrenceEnd: RecurrenceEnd.onDate,
      recurrenceEndDate: DateTime.now().add(const Duration(days: 365 * 3)),
      note: 'Documento già caricato in cartella per la prossima visita.',
    ),
    ReminderEntry(
      id: 'moka-controllo-peso',
      petName: 'Moka',
      title: 'Controllo peso di Moka',
      kind: EventKind.spot,
      dueAt: DateTime.now().add(const Duration(days: 1)),
      note: 'Rivedi andamento, peso e note cliniche prima della chiamata.',
    ),
    ReminderEntry(
      id: 'moka-ciclo-antibiotico',
      petName: 'Moka',
      title: 'Ciclo antibiotico di Moka',
      kind: EventKind.course,
      dueAt: DateTime.now().subtract(const Duration(days: 2)),
      courseDurationDays: 7,
      doseTimes: const ['08:00', '20:00'],
      note: 'Una compressa mattina e sera, insieme al cibo.',
    ),
    ReminderEntry(
      id: 'oliver-controllo-dentale',
      petName: 'Oliver',
      title: 'Controllo dentale di Oliver',
      kind: EventKind.spot,
      dueAt: DateTime.now().add(const Duration(days: 7)),
      note:
          'Porta il libretto sanitario e conferma la disponibilità con la clinica.',
    ),
    ReminderEntry(
      id: 'rex-controllo-uvb',
      petName: 'Rex',
      title: 'Controllo UVB terrario di Rex',
      kind: EventKind.recurring,
      dueAt: DateTime.now().add(const Duration(days: 3)),
      intervalUnit: IntervalUnit.months,
      intervalValue: 6,
      note: 'Verifica intensità della lampada UVB e temperatura del terrario.',
    ),
    ReminderEntry(
      id: 'pico-becco-unghie',
      petName: 'Pico',
      title: 'Controllo becco e unghie di Pico',
      kind: EventKind.spot,
      dueAt: DateTime.now().add(const Duration(days: 30)),
      note: 'Controllo di routine su becco, unghie e piumaggio.',
    ),
  ];
}

/// A reminder change that the server did not accept. The local state has
/// already been put back; the message is for the owner.
class ReminderSyncException implements Exception {
  const ReminderSyncException(this.message, {this.refused = false});

  final String message;

  /// The server answered no; otherwise it was not reached, and trying again may do.
  final bool refused;

  @override
  String toString() => message;
}
