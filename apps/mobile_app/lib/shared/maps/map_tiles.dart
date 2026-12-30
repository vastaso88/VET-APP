import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show NetworkImageLoadException;
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:http/retry.dart';

/// The name the app gives to the map tile servers (docs/compliance/20 §22): always ours, with
/// the page where the operator can be found. A browser sends its own name, which a page cannot
/// change, so on the web nothing is set.
const kMapUserAgent = 'Quokka/1.0 (+https://quokkapet.net)';

/// Diagnostic switch for a test build only (`--dart-define=MAP_TILE_CACHE=off`): tiles are then
/// fetched without flutter_map's on-disk cache, which every tile otherwise waits for before
/// any request is sent. Default: cache on. Never in tester or store builds: OpenStreetMap's
/// tile policy asks apps to cache.
const _tileCacheOff = String.fromEnvironment('MAP_TILE_CACHE') == 'off';

/// OpenStreetMap's tile usage policy (operations.osmfoundation.org/policies/tiles, read by the
/// Orchestrator on 12/12/2026): tiles are kept for at least 7 days and never re-asked with
/// no-cache. On the phone flutter_map keeps them on disk for this long whatever the server's
/// headers say; on the web the browser's own cache follows the server's headers.
const kMinimumTileFreshAge = Duration(days: 7);

/// A tile that neither loads nor fails within this time is reported as an error instead of
/// leaving the map grey with no sign of why.
const _tileRequestTimeout = Duration(seconds: 20);

/// One HTTP client for every map of the app, for the app's whole life. flutter_map closes a
/// client only when it created it itself, so this one is never closed; creating a provider
/// with its own client at every rebuild left one open client behind each time.
final http.Client _tileHttpClient = tileRetryClient(_TileDiagnosticsClient(http.Client()));

/// Retries a tile only on 503 (the server is momentarily down), with the library's growing
/// wait. Never on 429 or 403: the server said no, and asking again in the same round is
/// against the rule on external sites (CLAUDE.md, «Stop» on 403/429). Network errors are not
/// retried either.
@visibleForTesting
http.Client tileRetryClient(http.Client inner) => RetryClient(
      inner,
      when: (response) => response.statusCode == 503,
      whenError: (_, __) => false,
    );

/// At most this many lines per app run: enough to tell a cause, never a flood.
const _maxDiagnosticLines = 4;
int _diagnosticLines = 0;

/// Writes a short line to the device log (logcat tag `flutter`, also in release builds).
/// Never the tile address: at the zoom of the address picker z/x/y is a position, and the
/// logs carry no coordinates (CLAUDE.md, «Log senza dati personali»).
void _diagnose(String message) {
  if (_diagnosticLines >= _maxDiagnosticLines) return;
  _diagnosticLines++;
  debugPrint('[map-tiles] $message');
}

/// Tells, once, whether tile requests leave the phone and what comes back: status code or
/// error type only. Distinguishes "no request at all" (nothing logged) from "request sent,
/// refused or unanswered".
class _TileDiagnosticsClient extends http.BaseClient {
  _TileDiagnosticsClient(this._inner);

  final http.Client _inner;
  bool _reportedFirstAnswer = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    try {
      final response = await _inner.send(request).timeout(_tileRequestTimeout);
      if (!_reportedFirstAnswer || response.statusCode != 200 && response.statusCode != 304) {
        _reportedFirstAnswer = true;
        _diagnose('tile answer: HTTP ${response.statusCode}');
      }
      return response;
    } catch (error) {
      _diagnose('tile request failed: ${error.runtimeType}');
      rethrow;
    }
  }

  @override
  void close() => _inner.close();
}

/// Called by flutter_map when a tile cannot be shown. Only the error type and, for an HTTP
/// error, the status: never `error.toString()`, which contains the tile address.
void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) =>
    _diagnose(describeTileError(error));

/// The log line for a tile that could not be shown: error type and HTTP status, nothing else.
@visibleForTesting
String describeTileError(Object error) {
  final status = error is NetworkImageLoadException ? ' HTTP ${error.statusCode}' : '';
  return 'tile not shown: ${error.runtimeType}$status';
}

/// Every map of the app takes its tiles from here, so that the name is always the same.
/// `panBuffer: 0`: only the tiles on screen are asked for, never a ring around them in advance
/// (the OSM policy forbids prefetching).
TileLayer quokkaTileLayer({
  required String urlTemplate,
  List<String> subdomains = const ['a', 'b', 'c'],
}) {
  return TileLayer(
    urlTemplate: urlTemplate,
    subdomains: subdomains,
    userAgentPackageName: 'net.quokkapet.app',
    errorTileCallback: _onTileError,
    panBuffer: 0,
    tileProvider: NetworkTileProvider(
      headers: kIsWeb ? null : <String, String>{'User-Agent': kMapUserAgent},
      httpClient: _tileHttpClient,
      cachingProvider: _tileCacheOff
          ? const DisabledMapCachingProvider()
          : BuiltInMapCachingProvider.getOrCreateInstance(overrideFreshAge: kMinimumTileFreshAge),
    ),
  );
}
