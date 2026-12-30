import 'dart:async';

import 'package:flutter/material.dart';


import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/errors/app_network_error.dart';
import '../../../../shared/types/result.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../home/presentation/widgets/home_dashboard_primitives.dart';
import '../../../local_activities/data/local_activities_repository.dart';
import '../../../local_activities/domain/local_activity.dart';
import '../../../local_activities/presentation/pages/local_activity_detail_page.dart';
import '../../../location/data/address_geocoder.dart';
import '../../../location/data/device_location_service.dart';
import '../../../location/data/location_preference_store.dart';
import '../../../location/domain/coordinates.dart';
import '../../../location/domain/geo_math.dart';
import '../../../location/domain/supported_countries.dart';
import '../../../location/presentation/distance_label.dart';
import '../../../location/presentation/home_address_dialog.dart';
import '../../../location/presentation/location_failure_message.dart';
import '../../../nearby_places/data/coverage_opener.dart';
import '../../../nearby_places/data/radar_places_repository.dart';
import '../../../nearby_places/data/reverse_geocoder.dart';
import '../../../nearby_places/domain/radar_competence.dart';
import '../../../nearby_places/domain/radar_place.dart';
import '../../../nearby_places/presentation/pages/radar_map_page.dart';
import '../../../nearby_places/presentation/pages/report_missing_place_page.dart';
import '../../../nearby_places/presentation/radar_category.dart';
import '../../../nearby_places/presentation/radar_contributions.dart';
import '../../../nearby_places/presentation/radar_place_sheet.dart';
import '../../../nearby_places/presentation/widgets/radar_chip.dart';
import '../../../nearby_places/presentation/widgets/radar_map.dart';
import '../../../settings/data/unit_settings_store.dart';
import '../../../settings/domain/unit_conversion.dart';
import '../../../settings/presentation/pages/location_picker_page.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/empty_state.dart';

/// "Vicino a me": the pet-related places around the user's Località in
/// one page. Clinics, shops, dog parks and the other businesses come from
/// open datasets (OpenStreetMap, Overture) through the backend
/// (features/nearby_places); standing services users submitted come from
/// LocalActivitiesRepository. Dated events are not shown here: they have
/// their own section of the app. One radius and one set of category chips
/// drive the map and both lists.
///
/// The page is always centered on the Località chosen in Impostazioni
/// (current position or home). There is no default city: until a position
/// is known the page shows a loader, and without one it asks for it. A
/// position saved earlier shows the page at once; nothing else (GPS,
/// services, radar) holds the whole page back.
///
/// "Cerca intorno a" moves the page to another address or to a point of the map (the
/// owner, 28 December 2026): only while the page is open, the Località stays as it is.
class LocalEventsPage extends StatefulWidget {
  const LocalEventsPage({
    super.key,
    this.radarPlacesRepository,
    this.locationSampler = const GeolocatorLocationSampler(),
    this.contributions,
    this.geocoder,
    this.reverseGeocoder,
  });

  /// Injectable for tests; default to the backend's address search.
  final AddressGeocoder? geocoder;
  final ReverseGeocoder? reverseGeocoder;

  /// Injectable for tests; defaults to the real HTTP repository.
  final RadarPlacesRepository? radarPlacesRepository;

  /// Injectable for tests; defaults to the device GPS.
  final LocationSampler locationSampler;

  /// Injectable for tests; defaults to the real "Segnala!" backend. Its
  /// `onChanged` is replaced: the page reloads itself after a contribution.
  final RadarContributions? contributions;

  @override
  State<LocalEventsPage> createState() => _LocalEventsPageState();
}

class _LocalEventsPageState extends State<LocalEventsPage> {
  static const _radiusOptionsKm = [5.0, 10.0, 25.0, 50.0];
  static const _collapsedRows = 6;
  static const _collapsedRowsPerCategory = 3;

  /// Pauses before asking again when the backend is still importing the
  /// area: the import usually succeeds on a later attempt.
  static const _preparingRetryDelays = [Duration(seconds: 8), Duration(seconds: 15)];

  /// Categories offered as one-tap chips above the map, most used first.
  static const _quickCategories = [
    RadarCategory.veterinary,
    RadarCategory.shop,
    RadarCategory.dogPark,
    RadarCategory.grooming,
    RadarCategory.hotel,
    RadarCategory.shelter,
    RadarCategory.association,
  ];

  double _radiusKm = 10;

  /// The category shown; empty means all of them. At most one: the
  /// owner wants one category at a time, like the radius.
  Set<RadarCategory> _categories = const {};

  bool _showsCategory(RadarCategory category) =>
      _categories.isEmpty || _categories.contains(category);

  /// "Dichiarano di trattare animali esotici": only practices with a declared exotic-animal
  /// competence, optionally of one group (null: any group).
  bool _exoticOnly = false;
  ExoticGroup? _exoticGroup;

  /// The one list section open below the map (clinics are the
  /// veterinary one); null when all are closed, as they are at first.
  RadarCategory? _openSection;

  /// Service categories whose list is expanded past the first rows.
  final Set<RadarCategory> _expandedCategories = {};
  bool _showAllClinics = false;
  late Future<_LocalEventsViewData?> _dataFuture;

  /// Hand-entered services: shown as soon as they arrive, never waited for.
  List<LocalActivity> _activities = const [];
  static const _activitiesTimeout = Duration(seconds: 15);

  /// One GPS refresh per page opening (or explicit reload): the page's own
  /// reading must not start another one when it moves the page.
  bool _positionRefreshStarted = false;

  /// Set by [_resolveLocation]; the refresh starts only once the load is
  /// over, so that its reading is seen as a change and not swallowed by it.
  bool _positionRefreshDue = false;

  /// A fresh reading closer than this to the saved position leaves the page
  /// where it is: GPS noise indoors is tens of meters.
  static const _positionRefreshMeters = 250.0;

  /// Bumped whenever the radar answers on screen are thrown away: a retry
  /// loop of an older request must not write over the new ones.
  int _radarGeneration = 0;

  /// Contact for "this should not be listed", from the last radar answer.
  String? _supportContactEmail;

  /// The explanation before the system location prompt is shown at most
  /// once per visit to the page.
  bool _locationConsentAsked = false;

  /// One backend request per radius, kept for the page's lifetime so going
  /// back to a radius already seen is instant. The category chips never
  /// trigger a request: they only re-filter what is loaded.
  final Map<double, Future<Result<RadarPlacesResult>>> _radarFutures = {};

  /// Last answer per radius, shown while the same radius is loaded
  /// again after a contribution: the lists stay instead of emptying.
  final Map<double, Result<RadarPlacesResult>> _lastRadarResults = {};

  /// Reports, votes and ratings, reloading the radar when one goes through
  /// (a new pending place, a changed count) without the full-page loader.
  late final RadarContributions _contributions =
      (widget.contributions ?? RadarContributions(onChanged: () {})).reloading(_reloadRadar);

  void _reloadRadar() {
    if (mounted) {
      setState(_radarFutures.clear);
    }
  }

  void _openReportMissing(Coordinates center) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportMissingPlacePage(
          contributions: _contributions,
          initialPosition: center,
        ),
      ),
    );
  }

  /// The Località this page's data was loaded for, and whether a load is
  /// under way. Impostazioni saves the Località in the shared store; the
  /// page listens to it and reloads when it changes, but a load of its own
  /// also writes the store (a fresh GPS reading) and must not restart
  /// itself.
  String? _loadedLocationKey;

  /// Where the owner is looking instead of their Località; null for that one.
  ({Coordinates at, String label})? _elsewhere;
  bool _loadingLocation = false;

  static String _locationKey(UserLocationPreference preference) =>
      '${preference.mode}|${preference.home?.latitude},${preference.home?.longitude}|'
      '${preference.current?.latitude},${preference.current?.longitude}';

  @override
  void initState() {
    super.initState();
    LocationPreferenceStore.instance.addListener(_onLocationChanged);
    CoverageOpener.instance.addListener(_reloadRadar);
    _dataFuture = _loadData();
    unawaited(_loadActivities());
  }

  @override
  void dispose() {
    LocationPreferenceStore.instance.removeListener(_onLocationChanged);
    CoverageOpener.instance.removeListener(_reloadRadar);
    super.dispose();
  }

  void _onLocationChanged() {
    // Looking somewhere else, the page stays there.
    if (!mounted || _loadingLocation || _elsewhere != null) {
      return;
    }
    if (_locationKey(LocationPreferenceStore.instance.preference) == _loadedLocationKey) {
      return;
    }
    setState(() {
      _radarGeneration++;
      // The user has just chosen a Località: no need to ask about it again.
      _locationConsentAsked = true;
      _dataFuture = _loadData();
      _radarFutures.clear();
      _lastRadarResults.clear();
    });
  }

  /// Null when no position is available (see [_resolveLocation]).
  Future<_LocalEventsViewData?> _loadData() async {
    _loadingLocation = true;
    try {
      final location = _elsewhere?.at ?? await _resolveLocation();
      return location == null ? null : _LocalEventsViewData(referenceLocation: location);
    } finally {
      _loadedLocationKey = _locationKey(LocationPreferenceStore.instance.preference);
      _loadingLocation = false;
      if (_positionRefreshDue) {
        _positionRefreshDue = false;
        unawaited(_refreshPosition());
      }
    }
  }

  /// Standing services only: dated events belong to their own section. A
  /// slow or failed read leaves the list as it was.
  Future<void> _loadActivities() async {
    final List<LocalActivity> activities;
    try {
      activities = (await LocalActivitiesRepository()
              .loadActiveActivities()
              .timeout(_activitiesTimeout))
          .where((activity) => activity.startsAt == null)
          .toList();
    } catch (_) {
      return;
    }
    if (mounted) {
      setState(() => _activities = activities);
    }
  }

  /// The Località the user chose in Impostazioni. "Residenza" uses the saved
  /// home. "Posizione attuale" uses the last saved position at once and
  /// refreshes it from GPS in the background (see [_refreshPosition]); only
  /// without any saved position does the page wait for the GPS reading
  /// (asking for the permission only now, when it is needed). Null when no
  /// position is known - never a default city.
  Future<Coordinates?> _resolveLocation() async {
    final store = LocationPreferenceStore.instance;
    await store.ensureLoaded();
    final preference = store.preference;
    if (preference.mode == LocationMode.homeResidence && preference.home != null) {
      return preference.home;
    }

    // No position was ever known: explain why before the system prompt
    // appears (just-in-time, foreground only - see
    // docs/compliance/05_permessi_dispositivo_os.md). A user who already
    // has a saved position has been through this and is not asked again.
    final hasKnownPosition = preference.current != null || preference.home != null;
    if (!hasKnownPosition) {
      if (_locationConsentAsked) {
        return null;
      }
      _locationConsentAsked = true;
      final choice = await _askLocationConsent();
      if (choice == _LocationChoice.address) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _chooseAddress();
        });
        return null;
      }
      if (choice != _LocationChoice.allow) {
        return null;
      }
    }

    final saved = preference.current ?? preference.home;
    if (saved != null) {
      if (!_positionRefreshStarted) {
        _positionRefreshStarted = true;
        _positionRefreshDue = true;
      }
      return saved;
    }

    final reading = await widget.locationSampler.requestCurrentPosition();
    final coordinates = reading.coordinates;
    if (coordinates != null) {
      await store.update(
        preference.copyWith(
          mode: LocationMode.currentPosition,
          current: coordinates,
          currentSource: LocationSource.deviceGps,
          currentCapturedAt: DateTime.now(),
        ),
      );
      return coordinates;
    }
    return null;
  }

  /// A fresh GPS reading after the page is already shown on the saved
  /// position. Saved (and the page moved, via [_onLocationChanged]) only
  /// when the owner is clearly somewhere else; without a reading the saved
  /// position simply stays.
  Future<void> _refreshPosition() async {
    final reading = await widget.locationSampler.requestCurrentPosition();
    final fix = reading.coordinates;
    if (fix == null) {
      return;
    }
    final store = LocationPreferenceStore.instance;
    final preference = store.preference;
    // The owner chose "Residenza" in the meantime.
    if (preference.mode == LocationMode.homeResidence && preference.home != null) {
      return;
    }
    final current = preference.current;
    if (current != null && haversineMeters(current, fix) < _positionRefreshMeters) {
      return;
    }
    await store.update(
      preference.copyWith(
        mode: LocationMode.currentPosition,
        current: fix,
        currentSource: LocationSource.deviceGps,
        currentCapturedAt: DateTime.now(),
      ),
    );
  }

  void _lookAround(Coordinates at, String label) {
    if (!mounted) return;
    setState(() {
      _elsewhere = (at: at, label: label);
      _radarGeneration++;
      _dataFuture = _loadData();
      _radarFutures.clear();
      _lastRadarResults.clear();
    });
  }

  /// What the page is centred on, in words.
  String _aroundLabel() {
    if (_elsewhere case final elsewhere?) return elsewhere.label;
    final preference = LocationPreferenceStore.instance.preference;
    final home = preference.home != null &&
        (preference.mode == LocationMode.homeResidence || preference.current == null);
    return home
        ? context.l10n.settingsLocationHomeTitle
        : context.l10n.settingsLocationCurrentTitle;
  }

  Future<void> _chooseAround(Coordinates center) async {
    final l10n = context.l10n;
    final home = LocationPreferenceStore.instance.preference.home;
    final choice = await showModalBottomSheet<_Around>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(l10n.localEventsAround, style: AppTextStyles.title),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final (value, icon, label) in [
              (_Around.here, Icons.my_location_rounded, l10n.localEventsAroundHere),
              if (home != null)
                (_Around.home, Icons.home_outlined, l10n.settingsLocationHomeTitle),
              (_Around.address, Icons.search_rounded, l10n.localEventsAroundAddress),
              (_Around.map, Icons.map_outlined, l10n.localEventsAroundMap),
            ])
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                leading: Icon(icon, color: AppColors.primary),
                title: Text(label),
                onTap: () => Navigator.of(sheetContext).pop(value),
              ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(l10n.localEventsAroundNote, style: AppTextStyles.caption),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case _Around.here:
        final reading = await widget.locationSampler.requestCurrentPosition();
        if (!mounted) return;
        if (reading.coordinates case final here?) {
          _lookAround(here, l10n.settingsLocationCurrentTitle);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(locationFailureMessage(l10n, reading.failure!))));
        }
      case _Around.home:
        _lookAround(home!, l10n.settingsLocationHomeTitle);
      case _Around.address:
        final found = await showDialog<GeocodedAddress>(
          context: context,
          builder: (_) => HomeAddressDialog.elsewhere(
            title: l10n.localEventsAroundAddress,
            confirmLabel: l10n.localEventsAroundSearch,
            geocoder: widget.geocoder,
          ),
        );
        if (found != null) _lookAround(found.coordinates, found.displayLabel);
      case _Around.map:
        final found = await Navigator.of(context).push<GeocodedAddress>(
          MaterialPageRoute(
            builder: (_) => LocationPickerPage(
              initialPosition: center,
              initialZoom: 13,
              locationSampler: widget.locationSampler,
              reverseGeocoder: widget.reverseGeocoder,
            ),
          ),
        );
        if (found != null) _lookAround(found.coordinates, found.displayLabel);
    }
  }

  Future<_LocationChoice?> _askLocationConsent() async {
    // The first load starts in initState, before there is a frame to
    // attach a dialog to.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      return null;
    }
    return showDialog<_LocationChoice>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.localEventsConsentTitle),
        content: Text(dialogContext.l10n.localEventsConsentBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(_LocationChoice.address),
            child: Text(dialogContext.l10n.localEventsConsentChooseAddress),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(_LocationChoice.allow),
            child: Text(dialogContext.l10n.localEventsConsentAllow),
          ),
        ],
      ),
    );
  }

  Future<Result<RadarPlacesResult>> _radarFor(double radiusKm) {
    return _radarFutures.putIfAbsent(radiusKm, () => _loadRadar(radiusKm));
  }

  Future<Result<RadarPlacesResult>> _loadRadar(double radiusKm) async {
    final data = await _dataFuture;
    if (data == null) {
      return Result.failure(const AppNetworkError(code: 'radar_places_no_location'));
    }
    final generation = _radarGeneration;
    final repository = widget.radarPlacesRepository ?? RadarPlacesRepository();
    var result = await repository.loadNearby(center: data.referenceLocation, radiusKm: radiusKm);
    for (final delay in _preparingRetryDelays) {
      final stillPreparing = result.fold(
        onSuccess: (_) => false,
        onFailure: (error) => error.code == RadarPlacesRepository.preparingErrorCode,
      );
      if (!stillPreparing || !mounted || generation != _radarGeneration) {
        break;
      }
      // While it waits the page says the area is being prepared, with
      // «Riprova», instead of a bare loader.
      setState(() => _lastRadarResults[radiusKm] = result);
      await Future<void>.delayed(delay);
      if (!mounted || generation != _radarGeneration) {
        return result;
      }
      result = await repository.loadNearby(center: data.referenceLocation, radiusKm: radiusKm);
    }
    if (generation != _radarGeneration) {
      return result;
    }
    _lastRadarResults[radiusKm] = result;
    _supportContactEmail = result.fold(
      onSuccess: (value) => value.supportContactEmail ?? _supportContactEmail,
      onFailure: (_) => _supportContactEmail,
    );
    return result;
  }

  Future<void> _reload() async {
    setState(() {
      // An explicit "Riprova" may ask for the position again.
      _locationConsentAsked = false;
      _positionRefreshStarted = false;
      _radarGeneration++;
      _dataFuture = _loadData();
      _radarFutures.clear();
      _lastRadarResults.clear();
    });
    unawaited(_loadActivities());
    await _dataFuture;
  }

  /// Asks for an address here; once saved the store notifies and
  /// [_onLocationChanged] reloads this page.
  void _chooseAddress() => unawaited(setHomeResidence(context, useIt: true));

  void _retryRadarPlaces() {
    setState(() {
      _radarGeneration++;
      _radarFutures.remove(_radiusKm);
      _lastRadarResults.remove(_radiusKm);
    });
  }

  void _setFilters({double? radiusKm, Set<RadarCategory>? categories}) {
    setState(() {
      _radiusKm = radiusKm ?? _radiusKm;
      _categories = categories ?? _categories;
      _expandedCategories.clear();
      _showAllClinics = false;
    });
  }

  /// Tapping a category shows only that one, replacing the previous
  /// choice; tapping the active one again goes back to all of them.
  void _toggleQuickCategory(RadarCategory category) {
    final cleared = _categories.contains(category) && !_exoticOnly;
    _exoticOnly = false;
    _exoticGroup = null;
    _setFilters(categories: cleared ? const {} : {category});
    // The chip's own section opens with it: that is where its places are.
    setState(() => _openSection = cleared ? null : category);
  }

  /// "Dichiarano di trattare animali esotici" on: clinics only, their section open. Off: back
  /// to every category.
  void _toggleExotic() {
    final on = !_exoticOnly;
    _exoticOnly = on;
    _exoticGroup = null;
    _setFilters(categories: on ? const {RadarCategory.veterinary} : const {});
    setState(() => _openSection = on ? RadarCategory.veterinary : null);
  }

  void _clearFilters() {
    _exoticOnly = false;
    _exoticGroup = null;
    _setFilters(categories: const {});
  }

  /// Opens [category]'s section and closes the one that was open; tapping
  /// the open one closes it.
  void _toggleSection(RadarCategory category) {
    setState(() => _openSection = _openSection == category ? null : category);
  }

  Future<void> _openActivity(LocalActivity activity, double distanceMeters) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LocalActivityDetailPage(activity: activity, distanceMeters: distanceMeters),
      ),
    );
  }

  void _openMap(Coordinates center, List<RadarMapItem> items) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RadarMapPage(center: center, radiusKm: _radiusKm, items: items),
      ),
    );
  }

  void _openEntry(_RadarEntry entry) {
    final place = entry.place;
    if (place != null) {
      showRadarPlaceSheet(
        context,
        place,
        contributions: _contributions,
        supportContactEmail: _supportContactEmail,
      );
    } else {
      _openActivity(entry.activity!, entry.distanceMeters);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(title: context.l10n.localEventsTitle),
      body: SafeArea(
        child: FutureBuilder<_LocalEventsViewData?>(
          future: _dataFuture,
          builder: (context, snapshot) {
            // A new Località keeps the page on the previous one until it is
            // resolved (immediately when saved): no full-page loader then.
            if (snapshot.connectionState != ConnectionState.done && !snapshot.hasData) {
              return _PageLoader(label: context.l10n.localEventsLocating);
            }
            final data = snapshot.data;
            if (data == null) {
              return _NoLocationState(onChooseAddress: _chooseAddress, onRetry: _reload);
            }
            return FutureBuilder<Result<RadarPlacesResult>>(
              future: _radarFor(_radiusKm),
              builder: (context, radarSnapshot) {
                // While a newly selected radius loads, FutureBuilder still
                // holds the previous radius' data: do not show it as if it
                // were the answer for the new one. Null while the radar has
                // not answered: the page is shown anyway, its status line
                // says the search is running.
                final radarResult = radarSnapshot.connectionState == ConnectionState.done
                    ? radarSnapshot.data
                    : _lastRadarResults[_radiusKm];
                return _buildContent(data, radarResult);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(_LocalEventsViewData data, Result<RadarPlacesResult>? radarResult) {
    final radiusMeters = _radiusKm * 1000;
    final radar = radarResult is Success<RadarPlacesResult> ? radarResult.value : null;
    final failureCode = radarResult?.fold(onSuccess: (_) => null, onFailure: (error) => error.code);
    // Without a session the hand-entered services (demo rows, in a local
    // run) would sit next to "Accedi per vedere...": nothing is shown
    // then. A build with no backend at all is a preview, and says so.
    final showsActivities = failureCode != RadarPlacesRepository.signedOutErrorCode &&
        failureCode != RadarPlacesRepository.sessionExpiredErrorCode;

    final activities = _activities
        .map(
          (activity) => (
            activity: activity,
            distanceMeters: haversineMeters(data.referenceLocation, activity.location),
          ),
        )
        .toList();

    final entries = <_RadarEntry>[
      ...activities
          .where((_) => showsActivities)
          .where((entry) => entry.distanceMeters <= radiusMeters)
          .map((entry) => _RadarEntry.activity(entry.activity, entry.distanceMeters)),
      ...(radar?.places ?? const <RadarPlace>[])
          .where((place) => place.distanceMeters <= radiusMeters)
          .map(_RadarEntry.place),
    ]
        .where((entry) => _showsCategory(entry.category))
        // Only practices whose own source declares the competence: a
        // hand-entered service never counts.
        .where(
          (entry) =>
              !_exoticOnly ||
              matchesExoticGroup(entry.place?.competences ?? const [], _exoticGroup),
        )
        .toList()
      ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));

    final clinics = entries.where((entry) => entry.category == RadarCategory.veterinary).toList();
    final services = entries.where((entry) => entry.category != RadarCategory.veterinary).toList();
    // What the list says when it has nothing: the filter wording only when a
    // filter other than «Tutti» is on; nothing when the clinics below have
    // places, or when the radar did not answer (its status says why).
    final filtered = _categories.isNotEmpty || _exoticOnly;
    final radiusLabel = formatKilometersIn(_radiusKm, UnitSettingsStore.instance.system);
    final String? noServicesLabel = clinics.isNotEmpty
        ? null
        : !filtered
            ? (radar == null ? null : context.l10n.localEventsNoServicesNearby)
            : _categories.contains(RadarCategory.veterinary) && !_exoticOnly
                ? context.l10n.localEventsCategoryNone(
                    context.l10n.localEventsClinicsHeader,
                    radiusLabel,
                  )
                : context.l10n.localEventsNoServices;

    final mapItems = <RadarMapItem>[
      ...entries.map(
        (entry) => RadarMapItem(
          category: entry.category,
          location: entry.location,
          label: entry.title,
          onTap: () => _openEntry(entry),
          pending: entry.place?.isPendingReport ?? false,
        ),
      ),
    ];

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.xxxl,
        ),
        children: [
          AppField(
            label: context.l10n.localEventsAround,
            child: PickerField(
              icon: Icons.place_outlined,
              text: _aroundLabel(),
              onTap: () => unawaited(_chooseAround(data.referenceLocation)),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _RadiusSelector(
            options: _radiusOptionsKm,
            selected: _radiusKm,
            onSelected: (value) => _setFilters(radiusKm: value),
          ),
          const SizedBox(height: AppSpacing.sm),
          _QuickCategoryBar(
            categories: _quickCategories,
            selected: _exoticOnly ? const {} : _categories,
            exoticOnly: _exoticOnly,
            onToggle: _toggleQuickCategory,
            onToggleExotic: _toggleExotic,
            onClear: _clearFilters,
          ),
          if (_exoticOnly) ...[
            const SizedBox(height: AppSpacing.sm),
            _ExoticFilter(
              selected: _exoticGroup,
              onSelected: (group) => setState(() => _exoticGroup = group),
              found: clinics.length,
              radiusKm: _radiusKm,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          _MapPreview(
            center: data.referenceLocation,
            radiusKm: _radiusKm,
            items: mapItems,
            onExpand: () => _openMap(data.referenceLocation, mapItems),
          ),
          const SizedBox(height: AppSpacing.sm),
          RadarLegend(categories: mapItems.map((item) => item.category).toSet()),
          const SizedBox(height: AppSpacing.md),
          _RadarStatus(result: radarResult, radiusKm: _radiusKm, onRetry: _retryRadarPlaces),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _openReportMissing(data.referenceLocation),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(context.l10n.localEventsReportMissing),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          DashboardSectionHeader(title: context.l10n.localEventsServicesHeader),
          const SizedBox(height: AppSpacing.md),
          _ServicesByCategory(
            entries: services,
            emptyLabel: noServicesLabel,
            selected: _categories.difference({RadarCategory.veterinary}),
            radiusKm: _radiusKm,
            openSection: _openSection,
            onToggleSection: _toggleSection,
            expanded: _expandedCategories,
            collapsedRows: _collapsedRowsPerCategory,
            onToggleExpanded: (category) => setState(
              () => _expandedCategories.contains(category)
                  ? _expandedCategories.remove(category)
                  : _expandedCategories.add(category),
            ),
            onOpen: _openEntry,
          ),
          // A section with nothing in it is not shown: «(0)» with an arrow
          // only invited the owner to open an empty list.
          if (_showsCategory(RadarCategory.veterinary) && clinics.isNotEmpty)
            _CollapsibleSection(
              category: RadarCategory.veterinary,
              title: context.l10n.localEventsCategoryCount(
                context.l10n.localEventsClinicsHeader,
                clinics.length,
              ),
              open: _openSection == RadarCategory.veterinary,
              onToggle: () => _toggleSection(RadarCategory.veterinary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.placesDisclaimerClinic, style: AppTextStyles.caption),
                  const SizedBox(height: AppSpacing.md),
                  _EntryList(
                    entries: clinics,
                    expanded: _showAllClinics,
                    collapsedRows: _collapsedRows,
                    emptyLabel: _exoticOnly
                        ? context.l10n.localEventsExoticNone(
                            formatKilometersIn(_radiusKm, UnitSettingsStore.instance.system),
                          )
                        : context.l10n.localEventsNoClinics,
                    onToggleExpanded: () => setState(() => _showAllClinics = !_showAllClinics),
                    rowBuilder: (entry) => _ClinicRow(entry: entry, onTap: () => _openEntry(entry)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

enum _LocationChoice { allow, address }

/// What «Cerca intorno a» offers.
enum _Around { here, home, address, map }

class _LocalEventsViewData {
  const _LocalEventsViewData({required this.referenceLocation});

  final Coordinates referenceLocation;
}

/// A standing (undated) thing near the user: either an OpenStreetMap place
/// or a user-submitted service. Lets the two sources share lists, markers
/// and filters.
class _RadarEntry {
  _RadarEntry.place(RadarPlace this.place)
      : activity = null,
        category = radarCategoryForPlace(place.type),
        title = place.name,
        location = place.location,
        distanceMeters = place.distanceMeters,
        addressLabel = place.addressLabel ?? place.city,
        typeLabel = radarPlaceTypeLabel(place.type);

  _RadarEntry.activity(LocalActivity this.activity, this.distanceMeters)
      : place = null,
        category = radarCategoryForActivity(activity),
        title = activity.title,
        location = activity.location,
        addressLabel = activity.addressLabel,
        typeLabel = activity.category;

  final RadarPlace? place;
  final LocalActivity? activity;
  final RadarCategory category;
  final String title;
  final Coordinates location;
  final double distanceMeters;
  final String? addressLabel;
  final String? typeLabel;
}

class _RadiusSelector extends StatelessWidget {
  const _RadiusSelector({required this.options, required this.selected, required this.onSelected});

  final List<double> options;
  final double selected;
  final ValueChanged<double> onSelected;

  @override
  Widget build(BuildContext context) {
    // Wrap, not a horizontal scroller: the radius is the page's main
    // control and every option must be visible at once on narrow phones.
    return Wrap(
      spacing: AppSpacing.sm,
      children: options
          .map(
            (option) => RadarChip(
              label: formatKilometersIn(option, UnitSettingsStore.instance.system),
              selected: selected == option,
              onTap: () => onSelected(option),
            ),
          )
          .toList(),
    );
  }
}

class _QuickCategoryBar extends StatelessWidget {
  const _QuickCategoryBar({
    required this.categories,
    required this.selected,
    required this.exoticOnly,
    required this.onToggle,
    required this.onToggleExotic,
    required this.onClear,
  });

  final List<RadarCategory> categories;
  final Set<RadarCategory> selected;
  final bool exoticOnly;
  final ValueChanged<RadarCategory> onToggle;
  final VoidCallback onToggleExotic;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: RadarChip(
              label: context.l10n.localEventsAll,
              selected: selected.isEmpty && !exoticOnly,
              onTap: onClear,
            ),
          ),
          ...categories.map(
            (category) => Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: RadarChip(
                label: category.label,
                icon: category.icon,
                iconColor: category.color,
                selected: selected.contains(category),
                onTap: () => onToggle(category),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: RadarChip(
              label: context.l10n.localEventsExoticChip,
              icon: Icons.cruelty_free_outlined,
              iconColor: RadarCategory.veterinary.color,
              selected: exoticOnly,
              onTap: onToggleExotic,
            ),
          ),
        ],
      ),
    );
  }
}

/// The group choice of "Dichiarano di trattare animali esotici", the disclaimer that the
/// competence is declared and not checked by Quokka, and what to do when
/// nothing is found (data are scarce: in many towns there is none yet).
class _ExoticFilter extends StatelessWidget {
  const _ExoticFilter({
    required this.selected,
    required this.onSelected,
    required this.found,
    required this.radiusKm,
  });

  final ExoticGroup? selected;
  final ValueChanged<ExoticGroup?> onSelected;
  final int found;
  final double radiusKm;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            RadarChip(
              label: context.l10n.localEventsExoticAllGroups,
              selected: selected == null,
              onTap: () => onSelected(null),
            ),
            for (final group in ExoticGroup.values)
              Tooltip(
                message:
                    group == ExoticGroup.smallMammal ? context.l10n.exoticGroupSmallMammalHint : '',
                child: RadarChip(
                  label: exoticGroupLabel(group),
                  selected: selected == group,
                  onTap: () => onSelected(group),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(context.l10n.localEventsExoticDisclaimer, style: AppTextStyles.caption),
        if (found == 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.localEventsExoticNone(
              formatKilometersIn(radiusKm, UnitSettingsStore.instance.system),
            ),
            style: AppTextStyles.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview({
    required this.center,
    required this.radiusKm,
    required this.items,
    required this.onExpand,
  });

  final Coordinates center;
  final double radiusKm;
  final List<RadarMapItem> items;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          children: [
            RadarMap(center: center, radiusKm: radiusKm, items: items),
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.sm,
              child: Material(
                color: AppColors.surface,
                shape: const CircleBorder(),
                elevation: 2,
                child: IconButton(
                  tooltip: context.l10n.localEventsMapFullscreen,
                  icon: const Icon(Icons.fullscreen),
                  onPressed: onExpand,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageLoader extends StatelessWidget {
  const _PageLoader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: PetLoader(label: label),
      ),
    );
  }
}

/// Shown instead of a map on some default city when the app has no
/// position to center on: GPS unavailable or denied, and no home saved.
class _NoLocationState extends StatelessWidget {
  const _NoLocationState({required this.onChooseAddress, required this.onRetry});

  final VoidCallback onChooseAddress;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return CenteredPageState(
      child: EmptyState(
        title: context.l10n.localEventsNoLocationTitle,
        text: context.l10n.localEventsNoLocationBody,
        action: Column(
          children: [
            FilledButton.icon(
              onPressed: onChooseAddress,
              icon: const Icon(Icons.place_outlined),
              label: Text(context.l10n.localEventsConsentChooseAddress),
            ),
            TextButton(onPressed: onRetry, child: Text(context.l10n.commonRetry)),
          ],
        ),
      ),
    );
  }
}

/// Loading, error and "served from an old import" states of the
/// OpenStreetMap part of the page.
class _RadarStatus extends StatelessWidget {
  const _RadarStatus({required this.result, required this.radiusKm, required this.onRetry});

  /// Null while the request is still running.
  final Result<RadarPlacesResult>? result;
  final double radiusKm;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final result = this.result;
    if (result == null) {
      return Row(
        children: [
          const PetLoader.small(),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              radiusKm > 10
                  ? context.l10n.localEventsSearchingRadius(
                      formatKilometersIn(radiusKm, UnitSettingsStore.instance.system),
                    )
                  : context.l10n.localEventsSearchingNearby,
              style: AppTextStyles.bodySmall,
            ),
          ),
        ],
      );
    }

    return result.fold(
      onFailure: (error) => Row(
        children: [
          Expanded(child: Text(error.message, style: AppTextStyles.bodySmall)),
          // Retrying cannot configure a backend.
          if (error.code != RadarPlacesRepository.notConfiguredErrorCode)
            TextButton(onPressed: onRetry, child: Text(context.l10n.commonRetry)),
        ],
      ),
      onSuccess: (value) {
        final coverage = value.coverageLevel;
        if (!value.isStale &&
            value.searchRadiusKm >= radiusKm &&
            coverage == RadarCoverageLevel.complete) {
          return const SizedBox.shrink();
        }
        final flag = supportedCountries
            .where((country) => country.code == value.countryCode)
            .map((country) => country.flag)
            .firstOrNull;
        final String message;
        if (value.isStale) {
          message = context.l10n.localEventsStale;
        } else if (value.searchRadiusKm < radiusKm) {
          message = context.l10n.localEventsPartialRadius(
            formatKilometersIn(value.searchRadiusKm, UnitSettingsStore.instance.system),
          );
        } else if (coverage == RadarCoverageLevel.unsupported) {
          message = context.l10n.localEventsCoverageUnsupported;
        } else {
          message = context.l10n.localEventsCoverageLimited;
        }
        return Text(flag == null ? message : '$flag $message', style: AppTextStyles.caption);
      },
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({
    required this.entries,
    required this.expanded,
    required this.collapsedRows,
    required this.emptyLabel,
    required this.onToggleExpanded,
    required this.rowBuilder,
  });

  final List<_RadarEntry> entries;
  final bool expanded;
  final int collapsedRows;
  final String emptyLabel;
  final VoidCallback onToggleExpanded;
  final Widget Function(_RadarEntry entry) rowBuilder;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Text(emptyLabel, style: AppTextStyles.bodySmall);
    }
    final visible = expanded ? entries : entries.take(collapsedRows);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...visible.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: rowBuilder(entry),
          ),
        ),
        if (entries.length > collapsedRows)
          TextButton(
            onPressed: onToggleExpanded,
            child: Text(
              expanded
                  ? context.l10n.localEventsShowLess
                  : context.l10n.localEventsShowAllCount(entries.length),
            ),
          ),
      ],
    );
  }
}

/// "Servizi nella zona" split by category, each with its count and its
/// nearest few. One list sorted by distance buried the scarce categories
/// (a handful of groomers) under the abundant ones (hundreds of dog
/// parks), to the point of looking like there were none.
class _ServicesByCategory extends StatelessWidget {
  const _ServicesByCategory({
    required this.entries,
    required this.emptyLabel,
    required this.selected,
    required this.radiusKm,
    required this.openSection,
    required this.onToggleSection,
    required this.expanded,
    required this.collapsedRows,
    required this.onToggleExpanded,
    required this.onOpen,
  });

  /// Sorted by distance.
  final List<_RadarEntry> entries;

  /// Said when there is nothing to list and no category was picked; null says
  /// nothing (see LocalEventsPage._buildContent).
  final String? emptyLabel;

  /// Categories the user picked (clinics excluded: they have their own
  /// section). A picked category with nothing nearby still gets a line, so
  /// it is clear the selection was applied rather than ignored.
  final Set<RadarCategory> selected;
  final double radiusKm;
  final RadarCategory? openSection;
  final ValueChanged<RadarCategory> onToggleSection;
  final Set<RadarCategory> expanded;
  final int collapsedRows;
  final ValueChanged<RadarCategory> onToggleExpanded;
  final ValueChanged<_RadarEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty && selected.isEmpty) {
      final label = emptyLabel;
      if (label == null) return const SizedBox.shrink();
      return Text(
        label,
        key: const ValueKey('radar-services-empty'),
        style: AppTextStyles.bodySmall,
      );
    }
    final groups = <Widget>[];
    for (final category in RadarCategory.values) {
      final group = entries.where((entry) => entry.category == category).toList();
      if (group.isEmpty) {
        if (selected.contains(category)) {
          groups.add(
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Row(
                children: [
                  Icon(category.icon, color: category.color, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      context.l10n.localEventsCategoryNone(
                        category.label,
                        formatKilometersIn(radiusKm, UnitSettingsStore.instance.system),
                      ),
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        continue;
      }
      final isExpanded = expanded.contains(category);
      groups.add(
        _CollapsibleSection(
          category: category,
          title: context.l10n.localEventsCategoryCount(category.label, group.length),
          open: openSection == category,
          onToggle: () => onToggleSection(category),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...(isExpanded ? group : group.take(collapsedRows)).map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _ServiceRow(entry: entry, onTap: () => onOpen(entry)),
                ),
              ),
              if (group.length > collapsedRows)
                TextButton(
                  onPressed: () => onToggleExpanded(category),
                  child: Text(
                    isExpanded
                        ? context.l10n.localEventsShowLess
                        : context.l10n.localEventsShowAllCategory(
                            category.label.toLowerCase(),
                            group.length,
                          ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: groups);
  }
}

/// One list section below the map: a header row with the category's
/// icon, its title with the count, and an arrow that opens and closes it.
/// The page keeps at most one open at a time.
class _CollapsibleSection extends StatelessWidget {
  const _CollapsibleSection({
    required this.category,
    required this.title,
    required this.open,
    required this.onToggle,
    required this.child,
  });

  final RadarCategory category;
  final String title;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              key: ValueKey('radar-section-${category.name}'),
              onTap: onToggle,
              borderRadius: BorderRadius.circular(AppRadii.medium),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(category.icon, color: category.color, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.expand_more,
                        color: AppColors.mutedText,
                        semanticLabel: open
                            ? context.l10n.localEventsSectionCollapse(title)
                            : context.l10n.localEventsSectionExpand(title),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: child,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.entry, required this.onTap});

  final _RadarEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final place = entry.place;
    final pending = place?.isPendingReport ?? false;
    return DashboardListRow(
      title: entry.title,
      subtitle: [
        if (pending) pendingPlaceLabel(place!),
        if (!pending && entry.typeLabel != null) entry.typeLabel!,
        if (entry.addressLabel != null) entry.addressLabel!,
        formatDistance(entry.distanceMeters),
      ].join(' · '),
      leading: RadarCategoryBadge(category: entry.category, pending: pending),
      trailing: Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
      onTap: onTap,
    );
  }
}

/// Clinic row built for urgency: distance first, hours as stated, and the
/// two actions that matter (call, directions) one tap away.
class _ClinicRow extends StatelessWidget {
  const _ClinicRow({required this.entry, required this.onTap});

  final _RadarEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final place = entry.place;
    final hours = place?.openingHours;
    final pending = place?.isPendingReport ?? false;
    return DashboardListRow(
      title: entry.title,
      subtitle: [
        if (pending) pendingPlaceLabel(place!),
        formatDistance(entry.distanceMeters),
        if (entry.addressLabel != null) entry.addressLabel!,
        if (hours != null) formatOpeningHours(hours),
      ].join(' · '),
      leading: RadarCategoryBadge(category: entry.category, pending: pending),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (place?.phone != null)
            IconButton(
              tooltip: context.l10n.localEventsCallTooltip(entry.title),
              icon: Icon(Icons.call, color: RadarCategory.veterinary.color),
              onPressed: () => callRadarPlace(place!),
            ),
          IconButton(
            tooltip: context.l10n.localEventsDirectionsTooltip(entry.title),
            icon: Icon(Icons.directions_outlined, color: AppColors.secondaryStrong),
            onPressed: () => openDirections(entry.location),
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
