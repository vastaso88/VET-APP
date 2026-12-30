import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/date/calendar_days.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../settings/data/unit_settings_store.dart';
import '../../../settings/domain/unit_conversion.dart';
import '../../../territory/domain/territory.dart';
import '../../data/events_repository.dart';
import '../../domain/event_entry.dart';
import '../../domain/event_filter.dart';
import '../event_labels.dart';
import '../widgets/official_calendars_card.dart';
import 'submit_event_page.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/regional_defaults.dart' show appCountryName;
import '../../../../shared/widgets/min_tap_target.dart';
import '../../../../shared/widgets/info_button.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';

typedef EventLinkLauncher = Future<void> Function(Uri url);

Future<void> _launchExternal(Uri url) async {
  await launchUrl(url, webOnlyWindowName: '_blank');
}

/// The clubs' calendars open in the browser, outside the app: the app never
/// loads those sites itself.
Future<void> _launchOutsideTheApp(Uri url) async {
  await launchUrl(url, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
}

/// Sezione "Eventi": elenco di eventi per animali, senza mappa: quelli del
/// paese, gli internazionali e quelli appena oltre confine.
/// Si apre sulla finestra "prossimi 30 giorni"; date, regione e tipo sono
/// filtri dell'utente. Toccare una card apre il sito ufficiale dell'evento (se
/// c'è un link: altrimenti la card non fa nulla). Date e link sono verificati
/// dal curatore sul sito dell'organizzatore e possono cambiare: l'avviso in
/// fondo lo dice.
class EventsPage extends StatefulWidget {
  const EventsPage({
    super.key,
    this.repository,
    this.launcher = _launchExternal,
    this.calendarLauncher = _launchOutsideTheApp,
    this.now = DateTime.now,
  });

  /// Iniettabili per i test (nessun backend, nessun browser, data fissa).
  final EventsRepository? repository;
  final EventLinkLauncher launcher;

  /// Opens a club's calendar of «Dove trovare gli eventi».
  final EventLinkLauncher calendarLauncher;
  final DateTime Function() now;

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  late final EventsRepository _repository = widget.repository ?? EventsRepository();
  late EventFilter _filter = EventFilter.defaultWindow(widget.now());
  late Future<EventsLoadResult> _future = _load();

  /// Only the dates picked in the calendar stay where they are. The others follow
  /// the calendar, so a page kept alive from yesterday (or a pull-to-refresh)
  /// never shows events that already ended.
  EventPeriod _period = EventPeriod.next30Days;

  /// Moves the window along when the day changed since it was set.
  bool _followToday(DateTime today) {
    final days = eventPeriodDays(_period, today);
    if (days == null || (_filter.from == days.from && _filter.to == days.to)) return false;
    _filter = _filter.copyWith(from: days.from, to: days.to);
    return true;
  }

  Future<EventsLoadResult> _load() => _repository.loadEvents(from: _filter.from, to: _filter.to);

  void _reload() {
    _followToday(dayOnly(widget.now()));
    setState(() {
      _future = _load();
    });
  }

  Future<void> _openSuggest() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const SubmitEventPage()),
    );
  }

  bool get _isDefaultView => _filter.isDefaultWindow(widget.now()) && !_filter.hasExtraFilters;

  void _resetFilters() {
    _period = EventPeriod.next30Days;
    _filter = EventFilter.defaultWindow(widget.now());
    _reload();
  }

  String _periodLabel(EventPeriod period) => switch (period) {
        EventPeriod.next30Days => context.l10n.eventsWindowDefault(defaultEventWindowDays),
        EventPeriod.today => context.l10n.eventsPeriodToday,
        EventPeriod.weekend => context.l10n.eventsPeriodWeekend,
        EventPeriod.month => context.l10n.eventsPeriodMonth,
        EventPeriod.custom => context.l10n.eventsPeriodCustom,
      };

  Future<void> _pickPeriod() async {
    final chosen = await _pickOne<EventPeriod>(
      title: context.l10n.eventsPickDatesHelp,
      options: EventPeriod.values,
      labelOf: _periodLabel,
      selected: _period,
    );
    final period = chosen?.value;
    if (period == null || !mounted) return;
    if (period == EventPeriod.custom) return _pickDates();
    _period = period;
    _reload();
  }

  Future<void> _pickDates() async {
    final today = dayOnly(widget.now());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year, today.month, today.day - 30),
      lastDate: DateTime(today.year + 2, today.month, today.day),
      initialDateRange: DateTimeRange(start: _filter.from, end: _filter.to),
      helpText: context.l10n.eventsPickDatesHelp,
      saveText: context.l10n.eventsPickDatesSave,
      // The dialog's own "write" mode has no gg/mm/aaaa slashes, and this
      // filter has no text field of its own to type into instead — hide
      // that mode rather than leave a typing path with no slashes.
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null || !mounted) return;
    _period = EventPeriod.custom;
    _filter = _filter.copyWith(from: dayOnly(picked.start), to: dayOnly(picked.end));
    _reload();
  }

  Future<void> _pickRegion(List<String> regions) async {
    final chosen = await _pickOne<String>(
      title: context.l10n.eventsPickRegionTitle,
      allLabel: context.l10n.eventsAllRegions,
      options: regions,
      labelOf: (region) => region,
      selected: _filter.region,
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _filter = chosen.isAll ? _filter.copyWith(clearRegion: true) : _filter.copyWith(region: chosen.value);
    });
  }

  Future<void> _pickType(List<String> types) async {
    final chosen = await _pickOne<String>(
      title: context.l10n.eventsPickTypeTitle,
      allLabel: context.l10n.eventsAllTypes,
      options: types,
      labelOf: eventTypeLabel,
      selected: _filter.eventType,
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _filter = chosen.isAll
          ? _filter.copyWith(clearEventType: true)
          : _filter.copyWith(eventType: chosen.value);
    });
  }

  Future<_Choice<T>?> _pickOne<T>({
    required String title,
    String? allLabel,
    required List<T> options,
    required String Function(T) labelOf,
    required T? selected,
  }) {
    return showModalBottomSheet<_Choice<T>>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
                child: Text(title, style: AppTextStyles.title),
              ),
              if (allLabel != null) ListTile(
                title: Text(allLabel),
                trailing: selected == null ? Icon(Icons.check_rounded, color: AppColors.primary) : null,
                onTap: () => Navigator.of(sheetContext).pop(_Choice<T>.all()),
              ),
              for (final option in options)
                ListTile(
                  title: Text(labelOf(option)),
                  trailing: option == selected ? Icon(Icons.check_rounded, color: AppColors.primary) : null,
                  onTap: () => Navigator.of(sheetContext).pop(_Choice<T>.value(option)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = dayOnly(widget.now());
    if (_followToday(today)) _future = _load();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(
        title: context.l10n.eventsTitle,
        actions: [
          OutlineIconButton(
            tooltip: context.l10n.eventsSuggestAction,
            icon: Icons.add_rounded,
            onPressed: _openSuggest,
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<EventsLoadResult>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(child: PetLoader(label: context.l10n.eventsSearching));
            }

            final result = snapshot.data ??
                const EventsLoadResult(events: [], failed: true);
            if (result.needsPlan) {
              return CenteredPageState(
                child: EmptyState.icon(
                  key: const ValueKey('events-needs-plan'),
                  icon: Icons.lock_outline_rounded,
                  text: context.l10n.eventsNeedsPlan,
                ),
              );
            }
            if (result.failed) {
              return CenteredPageState(
                child: EmptyState.icon(
                  icon: Icons.cloud_off_outlined,
                  text: context.l10n.eventsLoadError,
                  action: FilledButton(
                    onPressed: _reload,
                    child: Text(context.l10n.commonRetry),
                  ),
                ),
              );
            }

            final inWindow = filterEventsByWindow(result.events, _filter);
            final visible = applyEventFilter(result.events, _filter);

            return RefreshIndicator(
              onRefresh: () async {
                _reload();
                await _future;
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  0,
                  AppSpacing.page,
                  AppSpacing.xxxl,
                ),
                children: [
                  _FilterBar(
                    dateLabel: _period == EventPeriod.custom
                        ? eventWindowChipLabel(_filter, today)
                        : _periodLabel(_period),
                    regionLabel: _filter.region ?? context.l10n.eventsAllRegions,
                    typeLabel: _filter.eventType == null
                        ? context.l10n.eventsAllTypes
                        : eventTypeLabel(_filter.eventType!),
                    regionActive: _filter.region != null,
                    typeActive: _filter.eventType != null,
                    datesActive: !_filter.isDefaultWindow(today),
                    onPickDates: _pickPeriod,
                    onPickRegion: () => _pickRegion(availableRegions(inWindow)),
                    onPickType: () => _pickType(availableEventTypes(inWindow)),
                    onReset: _isDefaultView ? null : _resetFilters,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (visible.isEmpty) ...[
                    EmptyState(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      text: result.countryHasEvents
                          ? eventsEmptyMessage(_filter, today)
                          : context.l10n.eventsNoneInCountry,
                    ),
                    Center(
                      child: InfoButton(
                        about: context.l10n.eventsTitle,
                        text: _scopeNote(context, result.abroadRadiusKm),
                      ),
                    ),
                  ] else
                    for (final event in visible) ...[
                      _EventCard(event: event, launcher: widget.launcher),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  const SizedBox(height: AppSpacing.sm),
                  // An empty page is one centred block; under a list it stays on the left.
                  Text(
                    context.l10n.eventsDisclaimer,
                    style: AppTextStyles.caption,
                    textAlign: visible.isEmpty ? TextAlign.center : TextAlign.start,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (visible.isEmpty)
                    Align(child: _SuggestButton(onPressed: _openSuggest))
                  else
                    _InviteCard(onSuggest: _openSuggest),
                  const SizedBox(height: AppSpacing.lg),
                  OfficialCalendarsCard(onOpen: widget.calendarLauncher, today: today),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SuggestButton extends StatelessWidget {
  const _SuggestButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_circle_outline_rounded),
      label: Text(context.l10n.eventsSuggestAction),
    );
  }
}

/// Under the list: «Manca un evento?», one sentence and the button, for owners
/// and organisers alike. What the form needs is said in the form.
class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.onSuggest});

  final VoidCallback onSuggest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      key: const ValueKey('events-invite'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.eventsInviteTitle, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.eventsInviteBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          _SuggestButton(onPressed: onSuggest),
        ],
      ),
    );
  }
}

/// Which events the list is made of, for an owner who finds it empty.
String _scopeNote(BuildContext context, double? abroadRadiusKm) {
  if (abroadRadiusKm == null) return context.l10n.eventsCountryOnlyNote;
  return context.l10n
      .eventsScopeNote(formatKilometersIn(abroadRadiusKm, UnitSettingsStore.instance.system));
}

/// Esito di una scelta in un foglio di selezione: "tutti" oppure un valore.
/// Serve a distinguere "ho scelto Tutte" da "ho chiuso il foglio" (null).
class _Choice<T> {
  const _Choice.all()
      : isAll = true,
        value = null;
  const _Choice.value(T this.value) : isAll = false;

  final bool isAll;
  final T? value;
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.dateLabel,
    required this.regionLabel,
    required this.typeLabel,
    required this.regionActive,
    required this.typeActive,
    required this.datesActive,
    required this.onPickDates,
    required this.onPickRegion,
    required this.onPickType,
    required this.onReset,
  });

  final String dateLabel;
  final String regionLabel;
  final String typeLabel;
  final bool regionActive;
  final bool typeActive;
  final bool datesActive;
  final VoidCallback onPickDates;
  final VoidCallback onPickRegion;
  final VoidCallback onPickType;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      // The pills' own 48 px to touch already keep the rows apart.
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _FilterChip(icon: Icons.event_outlined, label: dateLabel, active: datesActive, onTap: onPickDates),
        _FilterChip(icon: Icons.place_outlined, label: regionLabel, active: regionActive, onTap: onPickRegion),
        _FilterChip(icon: Icons.category_outlined, label: typeLabel, active: typeActive, onTap: onPickType),
        if (onReset != null)
          TextButton(onPressed: onReset, child: Text(context.l10n.eventsReset)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.icon, required this.label, required this.active, required this.onTap});

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = active ? AppColors.onPrimary : AppColors.text;
    return MinTapTarget(
      onTap: onTap,
      child: Material(
        color: active ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(color: active ? AppColors.primary : AppColors.borderStrong),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: foreground, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.arrow_drop_down_rounded, size: 18, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.launcher});

  final EventEntry event;
  final EventLinkLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final url = event.launchableUrl;
    final cancelled = event.status == EventStatus.cancelled;
    final postponed = event.status == EventStatus.postponed;
    final place = event.placeLabel;
    final around = [
      if (event.city != null && (event.region?.isNotEmpty ?? false)) event.region!,
      if (event.country != currentTerritory().countryCode)
        appCountryName(event.country) ?? event.country,
    ];

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: url == null ? null : () => launcher(url),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  eventDateRangeLabel(event.startsOn, event.endsOn),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (cancelled || postponed) _Pill(
                  label: cancelled
                      ? context.l10n.eventsStatusCancelled
                      : context.l10n.eventsStatusPostponed,
                  danger: true,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            event.title,
            style: AppTextStyles.title.copyWith(
              decoration: cancelled ? TextDecoration.lineThrough : null,
            ),
          ),
          if (place.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.place_rounded, size: 18, color: AppColors.secondaryStrong),
                const SizedBox(width: 4),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: place,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                      children: [
                        for (final name in around)
                          TextSpan(
                            text: ' · $name',
                            style: AppTextStyles.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (event.venueName != null) ...[
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: Text(event.venueName!, style: AppTextStyles.bodySmall),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _Pill(label: eventTypeLabel(event.eventType)),
                    _Pill(label: event.level.label, emphasized: true),
                  ],
                ),
              ),
              if (url != null)
                Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.mutedText),
            ],
          ),
          if (event.organizerName != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              context.l10n.eventsOrganizedBy(event.organizerName!),
              style: AppTextStyles.caption,
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, this.emphasized = false, this.danger = false});

  final String label;
  final bool emphasized;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;
    if (danger) {
      background = AppColors.danger.withValues(alpha: 0.14);
      foreground = AppColors.danger;
    } else if (emphasized) {
      background = AppColors.secondarySoft;
      foreground = AppColors.primary;
    } else {
      background = AppColors.background;
      foreground = AppColors.secondaryText;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadii.pill)),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(color: foreground, fontWeight: FontWeight.w700),
      ),
    );
  }
}
