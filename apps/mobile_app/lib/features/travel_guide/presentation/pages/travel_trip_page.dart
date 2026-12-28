import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../design_system/atoms/whole_words_text.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../data/travel_trips_store.dart';
import '../../domain/travel_countries.dart';
import '../../domain/travel_guide_data.dart';
import '../../domain/travel_trip.dart';
import '../widgets/travel_briefing_view.dart';
import '../widgets/travel_point_row.dart';
import '../widgets/travel_trips_list.dart';

enum _Action { rename, who, delete }

/// The checklist of one saved trip: our rows in the order they are done, then the ones
/// the person adds. Every tick is kept at once, on this phone only.
class TravelTripPage extends StatefulWidget {
  const TravelTripPage({super.key, required this.tripId, this.data, this.today});

  final String tripId;

  /// Null: the page reads the file the app carries.
  final TravelGuideData? data;
  final DateTime? today;

  @override
  State<TravelTripPage> createState() => _TravelTripPageState();
}

class _TravelTripPageState extends State<TravelTripPage> {
  static final _store = TravelTripsStore.instance;

  late TravelGuideData? _data = widget.data;
  final _newRow = TextEditingController();
  final _newRowFocus = FocusNode();

  /// Worked out once, when the page opens: they stay marked until it closes.
  Set<String>? _newKeys;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _newRow.dispose();
    _newRowFocus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = _data ?? await TravelGuideData.load();
    await _store.ensureLoaded();
    try {
      await PetDemoStore.instance.ensureHydrated();
    } catch (_) {
      // The names kept with the trip are enough.
    }
    if (!mounted) return;
    setState(() => _data = data);
    await _markSeen();
  }

  TripToday? _todayOf(TravelTrip trip) {
    final data = _data;
    if (data == null) return null;
    return TripToday.of(
      trip,
      data: data,
      pets: PetDemoStore.instance.list(),
      today: widget.today ?? DateTime.now(),
    );
  }

  Future<void> _markSeen() async {
    final trip = _store.byId(widget.tripId);
    final today = trip == null ? null : _todayOf(trip);
    if (today == null || today.rulesTooOld) return;
    _newKeys ??= today.newKeys;
    await _store.update(
      widget.tripId,
      (trip) => trip.copyWith(seen: {for (final row in today.rows) row.key}),
    );
  }

  void _tick(TripToday today, TripRow row, bool on) => unawaited(_store.update(
        widget.tripId,
        (trip) => trip.copyWith(done: trip.doneAfterTick(today.rows, row, on: on)),
      ));

  void _changeRow(String id, TripOwnRow? Function(TripOwnRow row) change) =>
      unawaited(_store.update(
        widget.tripId,
        (trip) => trip.copyWith(ownRows: [
          for (final row in trip.ownRows)
            if (row.id != id) row else if (change(row) case final changed?) changed,
        ]),
      ));

  void _addRow() {
    final text = _newRow.text.trim();
    // Ready for the next one: the keyboard stays.
    _newRowFocus.requestFocus();
    if (text.isEmpty) return;
    _newRow.clear();
    unawaited(_store.update(
      widget.tripId,
      (trip) => trip.copyWith(
        ownRows: [...trip.ownRows, TripOwnRow(id: TravelTripsStore.newId(), text: text)],
      ),
    ));
  }

  Future<void> _editRow(TripOwnRow row) async {
    final text = await _askText(
      title: context.l10n.travelTripEditRow,
      label: context.l10n.travelTripRowLabel,
      text: row.text,
      maxLength: TravelTrip.maxRowLength,
    );
    if (text == null || text.isEmpty) return;
    _changeRow(row.id, (row) => row.copyWith(text: text));
  }

  void _deleteRow(TripOwnRow row, int index) {
    _changeRow(row.id, (_) => null);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(context.l10n.travelTripRowDeleted),
        // With an action it would stay until touched.
        persist: false,
        action: SnackBarAction(
          label: context.l10n.travelTripUndo,
          onPressed: () => unawaited(_store.update(widget.tripId, (trip) {
            final rows = [...trip.ownRows];
            return trip.copyWith(ownRows: rows..insert(index.clamp(0, rows.length), row));
          })),
        ),
      ));
  }

  Future<void> _run(_Action action, TravelTrip trip) async {
    final l10n = context.l10n;
    switch (action) {
      case _Action.rename:
        final name = await _askText(
          title: l10n.travelTripRename,
          label: l10n.travelTripNameLabel,
          text: trip.name,
          maxLength: TravelTrip.maxNameLength,
        );
        if (name != null) await _store.update(trip.id, (trip) => trip.copyWith(name: name));
      case _Action.who:
        final travellers = await showDialog<List<TripTraveller>>(
          context: context,
          builder: (_) => _WhoDialog(trip: trip),
        );
        if (travellers == null || !mounted) return;
        final joining = [
          for (final one in travellers)
            if (!trip.travellers.contains(one)) one,
        ];
        final before = _todayOf(trip);
        final after = _todayOf(trip.copyWith(travellers: travellers));
        final nextDone = before == null || after == null
            ? trip.done
            : trip.doneWhenTravellersChange(before.rows, after.rows, travellers);
        // What was done for the others is not done for who has just joined.
        final reopened = {
          if (before != null && after != null && joining.isNotEmpty)
            for (final row in after.rows)
              if (!nextDone.contains(row.key) &&
                  before.rows.any((old) => old.baseKey == row.baseKey && trip.isDone(old)))
                row.key,
        };
        await _store.update(
          trip.id,
          (trip) => trip.copyWith(travellers: travellers, done: nextDone),
        );
        if (reopened.isNotEmpty && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(l10n
                .travelTripRowsReopened(joining.map((one) => travellerName(l10n, one)).join(', '))),
          ));
        }
        // The rows that come and go with them are their doing, not news.
        await _markSeen();
      case _Action.delete:
        final sure = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.travelTripDeleteTitle),
            content: Text(l10n.travelTripDeleteBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.commonDelete),
              ),
            ],
          ),
        );
        if (sure != true || !mounted) return;
        Navigator.of(context).pop();
        await _store.remove(trip.id);
    }
  }

  Future<String?> _askText({
    required String title,
    required String label,
    required String text,
    required int maxLength,
  }) =>
      showDialog<String>(
        context: context,
        builder: (_) => _TextDialog(title: title, label: label, text: text, maxLength: maxLength),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final trip = _store.byId(widget.tripId);
        final today = trip == null ? null : _todayOf(trip);
        final l10n = context.l10n;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: PageHeader(
            title: trip == null
                ? l10n.aroundWorldTitle
                : trip.name.isEmpty
                    ? tripRoute(context, trip)
                    : trip.name,
            actions: [
              if (trip != null)
                PopupMenuButton<_Action>(
                  tooltip: l10n.travelTripMenu,
                  style: OutlineIconButton.look,
                  icon: Icon(Icons.more_vert_rounded, color: AppColors.primary),
                  onSelected: (action) => _run(action, trip),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: _Action.rename, child: Text(l10n.travelTripRename)),
                    if (PetDemoStore.instance.list().isNotEmpty)
                      PopupMenuItem(value: _Action.who, child: Text(l10n.travelTripChangeWho)),
                    PopupMenuItem(
                      value: _Action.delete,
                      child: Text(l10n.travelTripDelete, style: TextStyle(color: AppColors.danger)),
                    ),
                  ],
                ),
            ],
          ),
          body: SafeArea(
            child: today == null ? const Center(child: PetLoader()) : _list(context, today),
          ),
        );
      },
    );
  }

  Widget _list(BuildContext context, TripToday today) {
    final l10n = context.l10n;
    final trip = today.trip;
    final from = travelCountryByCode(trip.fromCode);
    final to = travelCountryByCode(trip.toCode);
    if (from == null || to == null) return const SizedBox.shrink();
    final who = today.travellers.map((one) => travellerName(l10n, one)).join(', ');
    final newKeys = _newKeys ?? const <String>{};
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xxxl,
      ),
      children: [
        Text(
          trip.name.isEmpty ? who : '${tripRoute(context, trip)} · $who',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        TripProgress(today: today),
        const SizedBox(height: AppSpacing.md),
        TravelShortNotice(rulesCheckedOn: _data?.rulesCheckedOn),
        if (today.rulesTooOld)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: TravelNotice(text: l10n.aroundWorldRulesTooOld),
          )
        else
          for (final point in today.briefing.there.where(travelNotesOnly.contains))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(travelPointDetail(l10n, point, ''), style: AppTextStyles.bodySmall),
            ),
        const SizedBox(height: AppSpacing.lg),
        TravelAsk(briefing: today.briefing, from: from, to: to),
        if (newKeys.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              l10n.travelTripRulesChanged,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.warningStrong,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ..._sections(context, today, from, to, newKeys),
        _heading(l10n.travelTripPartOwn),
        for (final (index, row) in trip.ownRows.indexed) _ownRow(l10n, row, index),
        if (trip.ownRows.length < TravelTrip.maxOwnRows)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppField(
                  label: l10n.travelTripAddRow,
                  child: TextField(
                    key: const ValueKey('trip-new-row'),
                    controller: _newRow,
                    focusNode: _newRowFocus,
                    maxLength: TravelTrip.maxRowLength,
                    // The limit without its counter: a row is a few words.
                    buildCounter: (_, {required currentLength, required isFocused, maxLength}) =>
                        null,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(hintText: l10n.travelTripAddRowHint),
                    onSubmitted: (_) => _addRow(),
                    onEditingComplete: () {},
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton.filled(
                tooltip: l10n.commonAdd,
                icon: Icon(Icons.add_rounded, color: AppColors.onPrimary),
                onPressed: _addRow,
              ),
            ],
          ),
        const SizedBox(height: AppSpacing.xl),
        TravelSites(briefing: today.briefing, to: to),
      ],
    );
  }

  /// All the rows of the trip by part; with several animals first the rows for all, then
  /// the list of each animal.
  List<Widget> _sections(
    BuildContext context,
    TripToday today,
    TravelCountry from,
    TravelCountry to,
    Set<String> newKeys,
  ) {
    final l10n = context.l10n;
    final split = today.rows.any((row) => row.traveller != null);
    final lists = <(String?, List<TripRow>)>[
      (
        split ? l10n.travelTripForAll : null,
        [
          for (final row in today.rows)
            if (row.traveller == null) row,
        ]
      ),
      if (split)
        for (final one in today.travellers)
          (
            travellerName(l10n, one),
            [
              for (final row in today.rows)
                if (row.traveller == one) row,
            ],
          ),
    ];
    return [
      for (final (title, rows) in lists)
        if (rows.isNotEmpty) ...[
          if (title != null) _heading(title),
          for (final part in TripPart.values)
            if (rows.any((row) => row.part == part)) ...[
              _partTitle(l10n, part, small: split, owner: title),
              for (final row in rows)
                if (row.part == part)
                  () {
                    final country = travelPointCountry(context, row.point, from: from, to: to);
                    return TravelPointRow(
                      key: ValueKey(row.key),
                      title: travelPointTitle(l10n, row.point, country),
                      detail: travelPointDetail(l10n, row.point, country),
                      when: travelPointWhen(l10n, row.point),
                      owner: row.traveller == null ? null : title,
                      done: today.trip.isDone(row),
                      isNew: newKeys.contains(row.key),
                      onChanged: (on) => _tick(today, row, on),
                    );
                  }(),
            ],
        ],
    ];
  }

  Widget _partTitle(AppLocalizations l10n, TripPart part, {required bool small, String? owner}) {
    final text = switch (part) {
      TripPart.first => l10n.travelTripPartFirst,
      TripPart.prepare => l10n.travelTripPartPrepare,
      TripPart.leaving => l10n.travelTripPartLeaving,
      TripPart.back => l10n.travelTripPartBack,
    };
    if (!small) return _heading(text);
    // With a name above it: a screen reader says it with the name, «Luna: Negli ultimi
    // giorni», not the same title again and again.
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Semantics(
        header: true,
        label: owner == null ? text : '$owner: $text',
        excludeSemantics: true,
        child: Text(
          text,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.secondaryStrong,
          ),
        ),
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.xs),
        child: Semantics(header: true, child: Text(text, style: AppTextStyles.title)),
      );

  Widget _ownRow(AppLocalizations l10n, TripOwnRow row, int index) => TripCheckRow(
        key: ValueKey('own-${row.id}'),
        done: row.done,
        onChanged: (on) => _changeRow(row.id, (row) => row.copyWith(done: on)),
        // The three dots of the reminders.
        trailing: PopupMenuButton<bool>(
          tooltip: '${l10n.travelTripEditRow}: ${row.text}',
          icon: Icon(Icons.more_vert_rounded, color: AppColors.text),
          onSelected: (edit) => edit ? unawaited(_editRow(row)) : _deleteRow(row, index),
          itemBuilder: (_) => [
            PopupMenuItem(value: true, child: Text(l10n.commonEdit)),
            PopupMenuItem(
              value: false,
              child: Text(l10n.commonDelete, style: TextStyle(color: AppColors.danger)),
            ),
          ],
        ),
        child: WholeWordsText(
          row.text,
          style: AppTextStyles.body.copyWith(
            color: row.done ? AppColors.mutedText : AppColors.text,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.text,
    required this.maxLength,
  });

  final String title;
  final String label;
  final String text;
  final int maxLength;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(widget.title),
        content: AppField(
          label: widget.label,
          child: TextField(
            controller: _controller,
            autofocus: true,
            maxLength: widget.maxLength,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _save(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(onPressed: _save, child: Text(context.l10n.commonSave)),
        ],
      );
}

/// Who goes along, changed after the trip was saved.
class _WhoDialog extends StatefulWidget {
  const _WhoDialog({required this.trip});

  final TravelTrip trip;

  @override
  State<_WhoDialog> createState() => _WhoDialogState();
}

class _WhoDialogState extends State<_WhoDialog> {
  late final Set<TripTraveller> _chosen = {...widget.trip.travellers};

  /// The pets of today, and whoever is on the trip and no longer among them.
  late final List<TripTraveller> _all = [
    for (final pet in PetDemoStore.instance.list()) TripTraveller.ofPet(pet),
    for (final one in widget.trip.travellers)
      if (PetDemoStore.instance.list().every((pet) => pet.id != one.petId)) one,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final travellers = [
      for (final one in _all)
        if (_chosen.contains(one)) one,
    ];
    return AlertDialog(
      scrollable: true,
      title: Text(context.l10n.travelTripChangeWho),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final one in _all)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(travellerName(l10n, one)),
              value: _chosen.contains(one),
              onChanged: (on) =>
                  setState(() => on == true ? _chosen.add(one) : _chosen.remove(one)),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: travellers.isEmpty ? null : () => Navigator.of(context).pop(travellers),
          child: Text(context.l10n.commonSave),
        ),
      ],
    );
  }
}
