import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/date/calendar_days.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../settings/data/unit_settings_store.dart';
import '../../../pets/presentation/widgets/species_figure.dart';
import '../../../settings/domain/unit_conversion.dart';
import '../../../territory/domain/territory.dart';
import '../../data/events_repository.dart';
import '../../domain/event_entry.dart';
import '../../domain/event_filter.dart';
import '../event_labels.dart';
import 'submit_event_page.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/regional_defaults.dart' show appCountryName;
import '../../../../shared/widgets/min_tap_target.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';

typedef EventLinkLauncher = Future<void> Function(Uri url);

Future<void> _launchExternal(Uri url) async {
  await launchUrl(url, webOnlyWindowName: '_blank');
}

/// Sezione "Eventi": elenco di eventi per animali, senza mappa: quelli del
/// paese, gli internazionali e quelli appena oltre confine.
/// Si apre sulla finestra "prossimi 30 giorni"; date, regione e tipo sono
/// filtri dell'utente. Toccare una card apre il sito ufficiale dell'evento (se
/// c'è un link: altrimenti la card non fa nulla). L'azione Dettagli apre
/// sempre la scheda nativa dell'evento, anche quando il link non è disponibile.
/// Date e link sono verificati
/// dal curatore sul sito dell'organizzatore e possono cambiare: l'avviso in
/// fondo lo dice.
class EventsPage extends StatefulWidget {
  const EventsPage({
    super.key,
    this.repository,
    this.launcher = _launchExternal,
    this.now = DateTime.now,
  });

  /// Iniettabili per i test (nessun backend, nessun browser, data fissa).
  final EventsRepository? repository;
  final EventLinkLauncher launcher;
  final DateTime Function() now;

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  late final EventsRepository _repository = widget.repository ?? EventsRepository();
  late EventFilter _filter = EventFilter.defaultWindow(widget.now());
  late Future<EventsLoadResult> _future = _load();

  /// True once the owner picked their own dates: only then the window stays
  /// where it is. Otherwise it follows the calendar, so a page kept alive from
  /// yesterday (or a pull-to-refresh) never shows events that already ended.
  bool _customDates = false;

  /// Moves the default window to today when the day changed since it was set.
  bool _followToday(DateTime today) {
    if (_customDates || _filter.from == today) return false;
    final window = EventFilter.defaultWindow(today);
    _filter = _filter.copyWith(from: window.from, to: window.to);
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
    _customDates = false;
    _filter = EventFilter.defaultWindow(widget.now());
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
    _customDates = true;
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
    required String allLabel,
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
              ListTile(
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
      backgroundColor: AppColors.surface,
      appBar: PageHeader(
        title: context.l10n.eventsTitle,
        actions: [
          OutlineIconButton(
            tonal: true,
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
                    dateLabel: eventWindowChipLabel(_filter, today),
                    regionLabel: _filter.region ?? context.l10n.eventsAllRegions,
                    typeLabel: _filter.eventType == null
                        ? context.l10n.eventsAllTypes
                        : eventTypeLabel(_filter.eventType!),
                    regionActive: _filter.region != null,
                    typeActive: _filter.eventType != null,
                    datesActive: !_filter.isDefaultWindow(today),
                    onPickDates: _pickDates,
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
                    Text(
                      _scopeNote(context, result.abroadRadiusKm),
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                    ),
                  ] else
                    for (var index = 0; index < visible.length; index++) ...[
                      if (index == 0 ||
                          visible[index - 1].startsOn.month != visible[index].startsOn.month ||
                          visible[index - 1].startsOn.year != visible[index].startsOn.year)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Semantics(
                            header: true,
                            child: Text(
                              formatAppDate(visible[index].startsOn, 'MMMM y'),
                              style: AppTextStyles.title,
                            ),
                          ),
                        ),
                      _EventCard(event: visible[index], launcher: widget.launcher, featured: index == 0),
                      SizedBox(height: index == 0 ? AppSpacing.md : AppSpacing.xs),
                    ],
                  const SizedBox(height: AppSpacing.sm),
                  if (visible.isNotEmpty) ...[
                    FilledButton.tonalIcon(
                      key: const ValueKey('events-suggest-inline'),
                      style: FilledButton.styleFrom(backgroundColor: AppColors.secondarySoft, foregroundColor: AppColors.text),
                      onPressed: _openSuggest,
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      label: Text(context.l10n.eventsSuggestAction),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  // An empty page is one centred block; under a list it stays on the left.
                  Text(
                    context.l10n.eventsDisclaimer,
                    style: AppTextStyles.caption,
                    textAlign: visible.isEmpty ? TextAlign.center : TextAlign.start,
                  ),
                  if (visible.isEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Align(
                      alignment: Alignment.center,
                      child: TextButton.icon(
                        key: const ValueKey('events-suggest-inline'),
                        onPressed: _openSuggest,
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        label: Text(context.l10n.eventsSuggestAction),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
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
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _FilterChip(label: dateLabel, active: datesActive || (!regionActive && !typeActive), onTap: onPickDates),
        _FilterChip(label: regionLabel, active: regionActive, onTap: onPickRegion),
        _FilterChip(label: typeLabel, active: typeActive, onTap: onPickType),
        if (onReset != null)
          TextButton(onPressed: onReset, child: Text(context.l10n.eventsReset)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = active ? AppColors.onPrimary : AppColors.text;
    return MinTapTarget(
      onTap: onTap,
      child: Material(
        color: active ? AppColors.primary : AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(color: active ? AppColors.primary : AppColors.secondarySoft),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: AppTextStyles.caption
                        .copyWith(color: foreground, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.launcher, required this.featured});

  final EventEntry event;
  final EventLinkLauncher launcher;
  final bool featured;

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

    void openDetails() => Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => EventDetailPage(event: event, launcher: launcher),
    ));
    // Retain every published field and the separate official-link/detail
    // actions. Compact the normal list; large text keeps the roomy layout.
    final compact = !featured && MediaQuery.sizeOf(context).width >= 360 &&
        MediaQuery.textScalerOf(context).scale(14) <= 19;
    if (compact) {
      return AppCard(
        canvasStyle: CanvasCardStyle.row,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        onTap: url == null ? null : () => launcher(url),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _EventTypeArtwork(event: event),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(event.title, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700,
              decoration: cancelled ? TextDecoration.lineThrough : null)),
            const SizedBox(height: 2),
            Wrap(spacing: AppSpacing.xs, runSpacing: 2, children: [
              Text(eventDateRangeLabel(event.startsOn, event.endsOn),
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary)),
              if (place.isNotEmpty)
                Text([place, ...around].join(' · '), style: AppTextStyles.bodySmall),
            ]),
            if (event.venueName != null)
              Text(event.venueName!, style: AppTextStyles.bodySmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(spacing: AppSpacing.xs, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
              if (cancelled || postponed)
                _Pill(label: cancelled ? context.l10n.eventsStatusCancelled : context.l10n.eventsStatusPostponed, danger: true),
              _Pill(label: eventTypeLabel(event.eventType)),
              _Pill(label: event.level.label, emphasized: true),
              if (url != null) Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.mutedText),
            ]),
            if (event.organizerName != null)
              Text(context.l10n.eventsOrganizedBy(event.organizerName!), style: AppTextStyles.caption),
          ])),
          IconButton(
            key: ValueKey('event-details-${event.id}'),
            tooltip: context.l10n.eventsDetails,
            onPressed: openDetails,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ]),
      );
    }
    final compactFeatured = featured && MediaQuery.sizeOf(context).width >= 360 &&
        MediaQuery.textScalerOf(context).scale(14) <= 19;
    final locationRows = <Widget>[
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
    ];
    return AppCard(
      canvasStyle: featured ? CanvasCardStyle.mint : CanvasCardStyle.row,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: featured ? AppSpacing.md : AppSpacing.sm),
      onTap: url == null ? null : () => launcher(url),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!featured) ...[
                _EventTypeArtwork(event: event),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                        decoration: cancelled ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      eventDateRangeLabel(event.startsOn, event.endsOn),
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
                    ),
                    if (cancelled || postponed) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _Pill(
                        label: cancelled ? context.l10n.eventsStatusCancelled : context.l10n.eventsStatusPostponed,
                        danger: true,
                      ),
                    ],
                    if (compactFeatured) ...locationRows,
                  ],
                ),
              ),
              if (featured) ...[
                const SizedBox(width: AppSpacing.sm),
                if (cancelled || postponed)
                  ExcludeSemantics(child: Icon(_eventIcon(event.eventType), size: 48, color: AppColors.primary))
                else
                  CanvasArtwork(
                    CanvasArt.calendar,
                    key: const ValueKey('events-feature-artwork'),
                    size: compactFeatured ? 72 : 48,
                  ),
              ] else IconButton(
                key: ValueKey('event-details-${event.id}'),
                tooltip: context.l10n.eventsDetails,
                onPressed: openDetails,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          if (!compactFeatured) ...locationRows,
          SizedBox(height: featured ? AppSpacing.md : AppSpacing.xs),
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
              if (featured)
                if (MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(14) <= 19)
                  TextButton(
                    key: ValueKey('event-details-${event.id}'),
                    onPressed: openDetails,
                    child: Text(context.l10n.eventsDetails),
                  )
                else IconButton(
                  key: ValueKey('event-details-${event.id}'),
                  tooltip: context.l10n.eventsDetails,
                  onPressed: openDetails,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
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

/// Use published category, never infer an event type from its title.
class _EventTypeArtwork extends StatelessWidget {
  const _EventTypeArtwork({required this.event});
  final EventEntry event;
  @override
  Widget build(BuildContext context) {
    final key = ValueKey('event-type-art-${event.id}');
    return ExcludeSemantics(child: switch (event.eventType) {
      'group_walk' => CanvasArtwork(CanvasArt.walk, key: key, size: 36),
      'cat_show' => SpeciesFigure(key: key, species: 'Gatto', size: 36, showBackground: false),
      'dog_show' => SpeciesFigure(key: key, species: 'Cane', size: 36, showBackground: false),
      _ => Icon(_eventIcon(event.eventType), key: key, size: 30, color: AppColors.primary),
    });
  }
}

IconData _eventIcon(String type) => switch (type) {
  'group_walk' => Icons.directions_walk_rounded,
  'cat_show' || 'dog_show' || 'breed_gathering' => Icons.pets_rounded,
  'adoption_day' || 'shelter_open_day' || 'charity_event' => Icons.favorite_outline_rounded,
  'dog_sport' || 'work_trial' => Icons.sports_rounded,
  _ => Icons.event_available_rounded,
};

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


/// Native read-only detail for the exact published catalogue entry. No
/// inferred opening hours, address, price, or official link are manufactured.
class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key, required this.event, this.launcher = _launchExternal});

  final EventEntry event;
  final EventLinkLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final url = event.launchableUrl;
    final country = appCountryName(event.country) ?? event.country;
    final location = [
      if (event.placeLabel.isNotEmpty) event.placeLabel,
      if (event.region != null && event.region!.trim().isNotEmpty &&
          event.region != event.placeLabel) event.region!,
      country,
      if (event.venueName != null && event.venueName!.trim().isNotEmpty) event.venueName!,
    ];
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: context.l10n.eventsDetailTitle),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            const Center(child: ExcludeSemantics(child: CanvasArtwork(CanvasArt.calendar, size: 116))),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(event.title, style: AppTextStyles.display, textAlign: TextAlign.center),
            ),
            const SizedBox(height: AppSpacing.xs),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  _Pill(label: eventTypeLabel(event.eventType)),
                  _Pill(label: event.level.label, emphasized: true),
                  if (event.status != EventStatus.published)
                    _Pill(
                      label: event.status == EventStatus.cancelled
                          ? context.l10n.eventsStatusCancelled
                          : context.l10n.eventsStatusPostponed,
                      danger: true,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _EventDetailRow(
              icon: Icons.calendar_today_outlined,
              label: context.l10n.eventsSuggestFieldDates,
              value: eventDateRangeLabel(event.startsOn, event.endsOn),
            ),
            const SizedBox(height: AppSpacing.sm),
            _EventDetailRow(icon: Icons.place_outlined, label: context.l10n.settingsSectionLocation, value: location.join(' · ')),
            if (event.organizerName != null && event.organizerName!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              _EventDetailRow(
                icon: Icons.groups_outlined,
                value: context.l10n.eventsOrganizedBy(event.organizerName!),
              ),
            ],
            if (event.description != null && event.description!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(event.description!, style: AppTextStyles.body),
            ],
            const SizedBox(height: AppSpacing.lg),
            Text(context.l10n.eventsDisclaimer, style: AppTextStyles.caption),
            if (url != null) ...[
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                key: const ValueKey('event-official-source'),
                onPressed: () => launcher(url),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(context.l10n.eventsOfficialSource),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EventDetailRow extends StatelessWidget {
  const _EventDetailRow({required this.icon, required this.value, this.label});

  final IconData icon;
  final String value;
  final String? label;

  @override
  Widget build(BuildContext context) => AppCard(
    canvasStyle: CanvasCardStyle.row,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.sm),
    child: Row(
      children: [
        ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(color: AppColors.secondarySoft, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (label != null) ...[
            Text(label!, style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.text, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
          ],
          Text(value, style: label == null ? AppTextStyles.body : AppTextStyles.bodySmall),
        ])),
      ],
    ),
  );
}
