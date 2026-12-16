import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../shared/auth/current_user.dart';
import '../../../shared/config/app_runtime_config_loader.dart';
import '../../../shared/errors/app_network_error.dart';
import '../../../shared/types/result.dart';
import '../../location/domain/coordinates.dart';
import '../domain/radar_data_source.dart';
import '../domain/radar_place.dart';
import '../../../l10n/l10n.dart';

/// Pet services around a point, from the backend's `POST /local-services/places/search`:
/// the point travels in the body, never in the address of the request, which the hosting
/// keeps in its request log. A backend older than this build only knows
/// `GET /local-services/places`, which is asked only then.
/// The radius is honored by the backend up to its configured maximum
/// (RADAR_SEARCH_RADIUS_KM); [RadarPlacesResult.searchRadiusKm] reports the
/// radius actually served.
class RadarPlacesRepository {
  RadarPlacesRepository({
    http.Client? client,
    AppRuntimeConfigLoader? configLoader,
    String? Function()? tokenProvider,
  })  : _client = client ?? http.Client(),
        _configLoader = configLoader ?? const AppRuntimeConfigLoader(),
        _tokenProvider = tokenProvider ?? CurrentUser.accessToken;

  final http.Client _client;
  final AppRuntimeConfigLoader _configLoader;
  final String? Function() _tokenProvider;

  // The first request for an area makes the backend import it from
  // OpenStreetMap (the backend gives up after ~40 s); later ones hit the
  // cache and answer immediately.
  static const _timeout = Duration(seconds: 55);

  /// How many places per category to ask for. Generous close by, where the
  /// user expects to see everything; tighter on wide searches, where the
  /// full set would be thousands of rows. Clinics are never capped by the
  /// backend whatever this value.
  static int perTypeLimitFor(double radiusKm) {
    if (radiusKm <= 10) return 400;
    if (radiusKm <= 25) return 150;
    return 80;
  }

  /// Error code of a failure worth retrying automatically after a pause.
  static const preparingErrorCode = 'radar_places_preparing';

  /// This build has no backend address (API_BASE_URL): a local preview,
  /// not something signing in can fix.
  static const notConfiguredErrorCode = 'radar_places_not_configured';

  /// No signed-in session on the device.
  static const signedOutErrorCode = 'radar_places_signed_out';

  /// The backend refused the session (401/403): expired or revoked token.
  static const sessionExpiredErrorCode = 'radar_places_session_expired';

  /// Imported datasets with their release and date, plus the contact for
  /// corrections, for "Fonti dati". Empty when signed out or unreachable:
  /// the page then shows the fixed attribution alone.
  Future<RadarSourcesInfo> loadSources() async {
    const nothing = RadarSourcesInfo();
    final baseUrl = _configLoader.load().apiBaseUrl;
    final token = _tokenProvider();
    if (baseUrl.isEmpty || token == null || token.isEmpty) {
      return nothing;
    }
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/local-services/sources'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        return nothing;
      }
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return RadarSourcesInfo(
        sources: (json['sources'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(RadarDataSource.tryFromJson)
            .whereType<RadarDataSource>()
            .toList(growable: false),
        supportContactEmail: _nonEmpty(json['support_contact_email']),
      );
    } catch (_) {
      return nothing;
    }
  }

  Future<Result<RadarPlacesResult>> loadNearby({
    required Coordinates center,
    required double radiusKm,
  }) async {
    final baseUrl = _configLoader.load().apiBaseUrl;
    // Two different situations that used to share one message ("Accedi
    // per vedere..."), which was wrong for a build without a backend.
    if (baseUrl.isEmpty) {
      return Result.failure(
        AppNetworkError(code: notConfiguredErrorCode, message: appL10n.placesErrNotConfigured),
      );
    }
    final token = _tokenProvider();
    if (token == null || token.isEmpty) {
      return Result.failure(
        AppNetworkError(code: signedOutErrorCode, message: appL10n.placesErrSignedOut),
      );
    }

    final search = {
      'latitude': center.latitude,
      'longitude': center.longitude,
      'radius_km': radiusKm,
      'per_type_limit': perTypeLimitFor(radiusKm),
    };

    try {
      var response = await _client
          .post(
            Uri.parse('$baseUrl/local-services/places/search'),
            headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
            body: jsonEncode(search),
          )
          .timeout(_timeout);
      if (response.statusCode == 404 || response.statusCode == 405) {
        // A backend older than this build: the old door, with the point in the address.
        final uri = Uri.parse('$baseUrl/local-services/places').replace(
          queryParameters: {for (final entry in search.entries) entry.key: '${entry.value}'},
        );
        response =
            await _client.get(uri, headers: {'Authorization': 'Bearer $token'}).timeout(_timeout);
      }

      if (const {502, 503, 504}.contains(response.statusCode)) {
        // The backend could not import this area from OpenStreetMap right
        // now (busy or rate-limited provider). Usually clears on its own.
        return Result.failure(
          AppNetworkError(code: preparingErrorCode, message: appL10n.placesErrPreparing),
        );
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        return Result.failure(
          AppNetworkError(
            code: sessionExpiredErrorCode,
            message: appL10n.placesErrSessionExpired,
          ),
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.failure(
          AppNetworkError(
            code: 'radar_places_http_${response.statusCode}',
            message: appL10n.placesErrLoadFailed,
          ),
        );
      }

      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final context = json['context'] as Map<String, dynamic>? ?? const {};
      final coverage = json['coverage'] as Map<String, dynamic>? ?? const {};
      final places = (json['places'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RadarPlace.tryFromJson)
          .whereType<RadarPlace>()
          .toList(growable: false);
      return Result.success(
        RadarPlacesResult(
          places: places,
          searchRadiusKm: (context['search_radius_km'] as num?)?.toDouble() ?? radiusKm,
          isStale: coverage['status'] == 'stale',
          countryCode: _nonEmpty(context['country']),
          coverageLevel: RadarCoverageLevel.parse(context['coverage_level']),
          supportContactEmail: _nonEmpty(json['support_contact_email']),
          refreshedAt: DateTime.tryParse(coverage['refreshed_at'] as String? ?? ''),
        ),
      );
    } on TimeoutException {
      return Result.failure<RadarPlacesResult>(
        AppNetworkError(code: preparingErrorCode, message: appL10n.placesErrPreparing),
      );
    } catch (e) {
      return Result.failure<RadarPlacesResult>(
        AppNetworkError(
          code: 'radar_places_unexpected_error',
          message: appL10n.placesErrLoadFailed,
          details: e,
        ),
      );
    }
  }
}

class RadarSourcesInfo {
  const RadarSourcesInfo({this.sources = const [], this.supportContactEmail});

  final List<RadarDataSource> sources;

  /// Where to ask for a correction or removal, as configured on the
  /// backend. Null when none is configured: the app then shows no address
  /// rather than one that may not be ours.
  final String? supportContactEmail;
}

/// How well the backend covers the searched country (`context.coverage_level`).
/// An answer from an older backend without the field counts as complete: the
/// app then shows no notice, exactly as before.
enum RadarCoverageLevel {
  complete,
  partial,
  live,
  unsupported;

  static RadarCoverageLevel parse(Object? value) {
    for (final level in RadarCoverageLevel.values) {
      if (level.name == value) return level;
    }
    return RadarCoverageLevel.complete;
  }
}

class RadarPlacesResult {
  const RadarPlacesResult({
    required this.places,
    required this.searchRadiusKm,
    this.isStale = false,
    this.countryCode,
    this.coverageLevel = RadarCoverageLevel.complete,
    this.refreshedAt,
    this.supportContactEmail,
  });

  final List<RadarPlace> places;
  final double searchRadiusKm;

  /// True when the backend could not refresh an expired area and is
  /// serving its previous import.
  final bool isStale;

  /// Supported country (ISO 3166-1 alpha-2) of the searched point, null
  /// outside every one, and how much of it the backend has imported.
  final String? countryCode;
  final RadarCoverageLevel coverageLevel;
  final DateTime? refreshedAt;

  /// Where to write about a place that should not be listed, as
  /// configured on the backend; null when none is configured.
  final String? supportContactEmail;
}

String? _nonEmpty(Object? value) {
  final text = value is String ? value.trim() : '';
  return text.isEmpty ? null : text;
}
