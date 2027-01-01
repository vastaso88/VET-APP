import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../shared/auth/current_user.dart';
import '../../../shared/config/app_runtime_config_loader.dart';
import '../../location/data/device_location_service.dart';
import '../../location/data/location_preference_store.dart';
import '../../location/domain/coordinates.dart';

/// Asks the backend to prepare the pet services around the owner when they
/// sign in or open the app, so a new owner, a traveller or someone who has
/// moved does not find an empty map (`POST /local-services/coverage/open`).
///
/// One position per opening, never the movements. The backend decides whether
/// anything is missing, and brings the nearest places first: each answer with
/// `more` is followed by a wider one. [notifyListeners] tells an open page that
/// new places are there. Best-effort: a failure changes nothing on screen.
class CoverageOpener extends ChangeNotifier {
  CoverageOpener({
    http.Client? client,
    AppRuntimeConfigLoader? configLoader,
    String? Function()? tokenProvider,
    LocationSampler? sampler,
    LocationPreferenceStore? store,
    DateTime Function()? clock,
  })  : _client = client ?? http.Client(),
        _configLoader = configLoader ?? const AppRuntimeConfigLoader(),
        _tokenProvider = tokenProvider ?? CurrentUser.accessToken,
        // Reads the position only where it is already allowed: never asks.
        _sampler = sampler ?? GeolocatorLocationSampler(explainFirst: () async => false),
        _store = store ?? LocationPreferenceStore.instance,
        _clock = clock ?? DateTime.now;

  static final CoverageOpener instance = CoverageOpener();

  final http.Client _client;
  final AppRuntimeConfigLoader _configLoader;
  final String? Function() _tokenProvider;
  final LocationSampler _sampler;
  final LocationPreferenceStore _store;
  final DateTime Function() _clock;

  static const _timeout = Duration(seconds: 55);

  DateTime? _lastOpening;
  Coordinates? _home;
  bool _waitingForPosition = false;
  bool _listening = false;

  /// Bumped at sign-out: an answer for the account that left is dropped.
  int _session = 0;

  /// The shell is up: the owner has just signed in or opened the app.
  Future<void> appOpened() async {
    _lastOpening = _clock();
    final session = _session;
    await _store.ensureLoaded();
    if (session != _session) return;
    _home = _store.preference.home;
    if (!_listening) {
      _listening = true;
      _store.addListener(_onPreferenceChanged);
    }
    _waitingForPosition = false;
    final position = await _position(session);
    if (session != _session) return;
    _waitingForPosition = position == null;
    if (position != null) await _open(position, session);
  }

  /// Back from the background: an opening of its own only on another day, for
  /// phones that keep the app alive for weeks.
  Future<void> appResumed() async {
    final last = _lastOpening;
    final now = _clock();
    if (last == null ||
        (last.year == now.year && last.month == now.month && last.day == now.day)) {
      return;
    }
    await appOpened();
  }

  /// Sign-out.
  void reset() {
    _session++;
    _lastOpening = null;
    _home = null;
    _waitingForPosition = false;
    if (_listening) _store.removeListener(_onPreferenceChanged);
    _listening = false;
  }

  /// The first position ever known (a new owner gives it after the opening) and
  /// a new home are the owner's own choices; a GPS refresh is not a reason.
  void _onPreferenceChanged() {
    final preference = _store.preference;
    final position = preference.home != _home
        ? preference.home
        : _waitingForPosition
            ? preference.current
            : null;
    _home = preference.home;
    if (position == null) return;
    _waitingForPosition = false;
    unawaited(_open(position, _session));
  }

  Future<Coordinates?> _position(int session) async {
    final saved = _store.preference;
    if (saved.mode == LocationMode.homeResidence && saved.home != null) return saved.home;
    final reading = (await _sampler.requestCurrentPosition()).coordinates;
    if (reading == null || session != _session) return saved.current ?? saved.home;
    await _store.update(
      _store.preference.copyWith(
        current: reading,
        currentSource: LocationSource.deviceGps,
        currentCapturedAt: _clock(),
      ),
    );
    return reading;
  }

  Future<void> _open(Coordinates position, int session) async {
    final baseUrl = _configLoader.load().apiBaseUrl;
    var reached = 0.0;
    while (baseUrl.isNotEmpty && session == _session) {
      final token = _tokenProvider();
      if (token == null || token.isEmpty) return;
      final Map<String, dynamic> answer;
      try {
        final response = await _client
            .post(
              Uri.parse('$baseUrl/local-services/coverage/open'),
              headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
              body: jsonEncode({'latitude': position.latitude, 'longitude': position.longitude}),
            )
            .timeout(_timeout);
        if (response.statusCode != 200) return;
        answer = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      } catch (_) {
        return;
      }
      final radius = (answer['radius_km'] as num?)?.toDouble() ?? 0;
      // A radius that does not grow would ask for ever.
      if (session != _session || answer['status'] != 'imported' || radius <= reached) return;
      reached = radius;
      notifyListeners();
      if (answer['more'] != true) return;
    }
  }
}
