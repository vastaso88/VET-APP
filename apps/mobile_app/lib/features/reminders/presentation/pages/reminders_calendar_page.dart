import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../../design_system/island/quokka_face.dart';
import '../../../../../design_system/tokens/app_colors.dart';
import '../../../../../design_system/tokens/app_spacing.dart';
import '../../../../../l10n/l10n.dart';
import '../../../notifications/presentation/notifications_off_banner.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../medical_records/data/medical_records_repository.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../application/calendar_activities.dart';
import '../../data/done_events_repository.dart';
import '../../data/reminder_answers_store.dart';
import '../../data/reminders_repository.dart';
import '../../domain/reminder_calendar.dart';
import '../widgets/reminder_completion_sheet.dart';
import '../../../../shared/widgets/pill_row.dart';
import '../widgets/kind_sign.dart';
import '../widgets/month_calendar.dart';
import '../widgets/pet_filter_bar.dart';
import '../widgets/reminder_page_parts.dart';
import 'reminder_create_edit_pages.dart';
import 'reminder_detail_page.dart';
import '../../../../shared/widgets/content_width.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/pet_loader.dart';

/// The three kinds of the form, one filter each.
enum _KindFilterOption {
  all(null),
  events(EventKind.spot),
  recurring(EventKind.recurring),
  courses(EventKind.course);

  const _KindFilterOption(this.kind);

  final EventKind? kind;

  bool matches(EventKind kind) => this.kind == null || this.kind == kind;

  String label(AppLocalizations l10n) => switch (this) {
        _KindFilterOption.all => l10n.remindersFilterAll,
        _KindFilterOption.events => l10n.remindersFilterEvents,
        _KindFilterOption.recurring => l10n.remindersFilterRecurring,
        _KindFilterOption.courses => l10n.remindersFilterCourses,
      };
}

/// The calendar: the month on its sheet, swiped sideways, the chosen day under it, the
/// filters at the bottom. A tap on a reminder opens its page.
class RemindersCalendarPage extends StatefulWidget {
  /// [initialDay]: the day it opens on; today otherwise.
  const RemindersCalendarPage({super.key, this.initialDay});

  final DateTime? initialDay;

  @override
  State<RemindersCalendarPage> createState() => _RemindersCalendarPageState();
}

class _RemindersCalendarPageState extends State<RemindersCalendarPage> {
  final RemindersRepository _repository = RemindersRepository();

  _KindFilterOption _kindFilter = _KindFilterOption.all;

  /// The id of the pet the calendar is filtered on (two pets may share a name).
  String? _petFilter;

  late final _month = MonthCalendarController(initialDay: widget.initialDay);

  /// The ids of the entries of the animals' histories and of the done events: they say
  /// which days a reminder was done, also from another phone.
  List<String> _recordIds = const [];
  List<String> _eventIds = const [];

  int? _remindersTick;
  Future<List<ReminderEntry>>? _remindersFuture;

  @override
  void initState() {
    super.initState();
    unawaited(LayoutSettingsStore.instance.ensureLoaded());
    unawaited(ReminderAnswersStore.instance.ensureLoaded());
    MedicalRecordsRepository.changes.addListener(_loadRecordIds);
    DoneEventsRepository.changes.addListener(_loadEventIds);
    unawaited(_loadRecordIds());
    unawaited(_loadEventIds());
  }

  /// The calendar does not wait for them; unread, only their ticks are missing.
  Future<void> _loadRecordIds() async {
    try {
      final records = await MedicalRecordsRepository().loadRecords();
      if (mounted) setState(() => _recordIds = [for (final record in records) record.id]);
    } catch (_) {}
  }

  Future<void> _loadEventIds() async {
    try {
      final events = await DoneEventsRepository().load();
      if (mounted) {
        setState(() => _eventIds = [for (final event in events) if (event.isDone) event.id]);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    MedicalRecordsRepository.changes.removeListener(_loadRecordIds);
    DoneEventsRepository.changes.removeListener(_loadEventIds);
    _month.dispose();
    super.dispose();
  }

  /// One read per change of the reminders: choosing a day or a filter does not
  /// read again (the page went back to its loader, and to the top, each time).
  Future<List<ReminderEntry>> _remindersFor(int tick) {
    final current = _remindersFuture;
    if (current != null && _remindersTick == tick) return current;
    _remindersTick = tick;
    return _remindersFuture = _repository.loadActiveReminders();
  }

  Future<void> _reload() async {
    // The page already rebuilds on its own via RemindersRepository.changes
    // (see the ValueListenableBuilder in build()) — this just forces one
    // more read for the "Riprova" retry button, which also re-attempts
    // ensureHydrated() since a failed hydration leaves _hydratedOwnerId
    // unset.
    setState(() {
      _remindersFuture = null;
    });
    await _repository.loadReminders();
  }

  void _openCreate(DateTime? day) {
    unawaited(() async {
      await PetDemoStore.instance.ensureHydrated();
      if (!mounted) return;
      final pets = PetDemoStore.instance.list();
      final pet = filteredPet(pets, _petFilter);
      await openReminderCreate(
        context,
        // Filtered on an animal: the new reminder is for that one.
        pets: pet == null ? pets : [pet],
        initialDay: day,
      );
      if (mounted) await _reload();
    }());
  }

  /// [shown] may be the copy of a day already done: its page is of the reminder itself.
  void _openDetail(ReminderEntry shown, List<ReminderEntry> loaded) {
    final reminder = loaded.firstWhere((one) => one.id == shown.id, orElse: () => shown);
    unawaited(
      Navigator.of(context)
          .push(
        MaterialPageRoute<void>(
            builder: (_) => ReminderDetailPage(reminder: reminder)),
      )
          .then((_) {
        if (mounted) {
          _reload();
        }
      }),
    );
  }

  /// Asks "Fatto? Registralo nello storico" and does what the owner answers.
  Future<void> _markDone(ReminderEntry reminder) async {
    await askToCompleteReminder(context, reminder);
    if (!mounted) return;
    await _reload();
  }

  Widget _block(Widget child) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 0),
        sliver: SliverToBoxAdapter(child: ContentWidth(child: child)),
      );

  /// The filters stay at the foot of the screen; where there is little room they are at
  /// the end of the page.
  static bool _isCramped(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 660 || MediaQuery.textScalerOf(context).scale(1) >= 1.5;

  Widget _filters(BuildContext context) {
    final pets = PetDemoStore.instance.list();
    return Column(
      key: const ValueKey('reminders-filters'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _KindFilterBar(
          selected: _kindFilter,
          onSelect: (kind) => setState(() => _kindFilter = kind),
        ),
        if (showsPetFilter(pets)) ...[
          const SizedBox(height: AppSpacing.xs),
          PetFilterBar(
            pets: pets,
            selected: filteredPet(pets, _petFilter)?.id,
            onSelect: (petId) => setState(() => _petFilter = petId),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([
          PetDemoStore.changes,
          LayoutSettingsStore.instance,
          ReminderAnswersStore.instance,
          _month,
        ]),
        builder: (context, _) => _page(context),
      );

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final cramped = _isCramped(context);
    return IslandPage.sliver(
      header: PageHeader(
        title: l10n.calendarTitle,
        showBack: true,
        ground: HeaderGround.island,
        face: QuokkaFace(hat: QuokkaHat.of(AppColors.scene.scene), width: 50),
        actions: [
          OutlineIconButton(
            key: const ValueKey('reminders-month-today'),
            tooltip: l10n.remindersTodayCapitalized,
            onPressed: () =>
                _month.goToToday(animated: !MediaQuery.disableAnimationsOf(context)),
            icon: Icons.today_rounded,
          ),
          OutlineIconButton(
            tooltip: l10n.remindersCreateTitle,
            onPressed: () => _openCreate(_month.selectedDay),
            icon: Icons.add_rounded,
          ),
        ],
      ),
      bottomBar: cramped
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.page, vertical: AppSpacing.xs),
                  child: _filters(context),
                ),
              ),
            ),
      sliver: ValueListenableBuilder<int>(
        valueListenable: RemindersRepository.changes,
        builder: (context, tick, _) => FutureBuilder<List<ReminderEntry>>(
          future: _remindersFor(tick),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              return _block(Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                child: Center(child: PetLoader(label: l10n.remindersLoadingTitle)),
              ));
            }

            if (snapshot.hasError) {
              return _block(EmptyState.icon(
                icon: Icons.wifi_off_outlined,
                title: l10n.remindersSyncErrorTitle,
                text: l10n.remindersSyncErrorBody,
                padding: EdgeInsets.zero,
                action: FilledButton(
                  onPressed: () => unawaited(_reload()),
                  child: Text(l10n.commonRetry),
                ),
              ));
            }

            final pets = PetDemoStore.instance.list();
            final filterPet = filteredPet(pets, _petFilter);
            final loaded = snapshot.data ?? const <ReminderEntry>[];
            final activities = CalendarActivities.of(
              loaded,
              now: DateTime.now(),
              answers: ReminderAnswersStore.instance.answers,
              askedFrom: ReminderAnswersStore.instance.askedFrom,
              recordIds: [..._recordIds, ..._eventIds],
            );
            final filtered = [
              for (final reminder in activities.entries)
                if (_kindFilter.matches(reminder.kind) &&
                    (filterPet == null || reminderIsOfPet(reminder, filterPet)))
                  reminder,
            ];

            return SliverMainAxisGroup(slivers: [
              _block(const NotificationsOffBanner()),
              _block(const ExactAlarmsOffBanner()),
              MonthCalendarView.sliver(
                controller: _month,
                reminders: filtered,
                doneOn: activities.doneOn,
                pets: filterPet == null ? pets : [filterPet],
                onAdd: _openCreate,
                onOpenReminder: (reminder, _) => _openDetail(reminder, loaded),
                onMarkDone: _markDone,
              ),
              if (cramped) _block(_filters(context)),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
            ]);
          },
        ),
      ),
    );
  }
}

class _KindFilterBar extends StatelessWidget {
  const _KindFilterBar({required this.selected, required this.onSelect});

  final _KindFilterOption selected;
  final ValueChanged<_KindFilterOption> onSelect;

  @override
  Widget build(BuildContext context) {
    return PillRow(
      bleeds: true,
      children: [
        for (final option in _KindFilterOption.values) ...[
          if (option != _KindFilterOption.all) const SizedBox(width: AppSpacing.sm),
          ReminderKindChip(
            label: option.label(context.l10n),
            leading: option.kind == null
                ? null
                : (ink) => ReminderKindSign(option.kind!, color: ink, size: 16, spoken: false),
            selected: selected == option,
            onTap: () => onSelect(option),
          ),
        ],
      ],
    );
  }
}
