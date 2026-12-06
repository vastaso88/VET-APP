import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/auth/current_user.dart';
import '../../../shared/config/app_runtime_config_loader.dart';
import '../../../l10n/l10n.dart';
import '../../location/domain/coordinates.dart';
import '../../territory/domain/territory.dart';
import '../domain/animal_policy.dart';
import '../domain/content_policy.dart';
import '../../billing/data/subscription_required_signal.dart';
import '../domain/listing_content.dart';
import '../domain/marketplace_listing.dart';
import '../domain/marketplace_restriction.dart';
import 'listing_photo_store.dart';

/// The search radius was missing, below the minimum or above the maximum
/// ([marketplaceMinRadiusKm] to [marketplaceMaxRadiusKm]). The backend refuses such a request too; this
/// is the same rule checked before anything is asked.
class InvalidListingRadiusException implements Exception {
  const InvalidListingRadiusException(this.radiusKm);

  final double? radiusKm;

  @override
  String toString() => 'Invalid marketplace radius: $radiusKm km '
      '($marketplaceMinRadiusKm to $marketplaceMaxRadiusKm km)';
}

/// The backend (or the app's own copy of the same rule) refused the ad. The
/// message is the one to show: "Sul Mercatino si vendono solo oggetti per
/// animali, non animali." when it offers an animal.
class ListingRejectedException implements Exception {
  const ListingRejectedException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// An ad cannot be published, edited or listed because the backend that
/// decides is unreachable. Ads of others are never read from the database
/// directly, so there is no fallback.
class ListingBackendUnavailableException implements Exception {
  const ListingBackendUnavailableException({this.answered = false});

  /// The server answered, only not with this (an older one, an error of its own): the
  /// connection is fine and must not be blamed.
  final bool answered;

  @override
  String toString() => appL10n.marketplaceBackendUnavailable;
}

/// Thrown when someone other than the author tries to change or delete a
/// listing, or the database refused the change for that reason.
class ListingPermissionException implements Exception {
  const ListingPermissionException();

  @override
  String toString() => appL10n.marketplacePermissionDenied;
}

/// True only for the listing's author. The app-side check mirrors the
/// marketplace_listings_update_own/delete_own RLS policies, which remain
/// the real boundary.
bool canManageListing(MarketplaceListing listing, String requesterId) =>
    requesterId.isNotEmpty && listing.ownerId == requesterId;

/// Optional Supabase client; without one, a session-lifetime local list is
/// the demo/no-backend store (and the only place the demo seed appears).
/// With one, the database is the only source: no seed, and write errors
/// reach the caller instead of being swallowed.
class MarketplaceRepository {
  MarketplaceRepository({
    SupabaseClient? client,
    ListingPhotoStore? photoStore,
    http.Client? httpClient,
    AppRuntimeConfigLoader? configLoader,
    String? Function()? tokenProvider,
  })  : _client = client,
        _localOnly = false,
        _local = _sharedLocal,
        _photoStore = photoStore ?? ListingPhotoStore(client: client),
        _http = httpClient,
        _configLoader = configLoader ?? const AppRuntimeConfigLoader(),
        _tokenProvider = tokenProvider ?? CurrentUser.accessToken;

  /// Isolated local store (tests, previews): never talks to Supabase.
  MarketplaceRepository.inMemory(List<MarketplaceListing> listings)
      : _client = null,
        _localOnly = true,
        _local = List<MarketplaceListing>.of(listings),
        _photoStore = ListingPhotoStore(localOnly: true),
        _http = null,
        _configLoader = const AppRuntimeConfigLoader(),
        _tokenProvider = CurrentUser.accessToken;

  static const _table = 'marketplace_listings';
  static final List<MarketplaceListing> _sharedLocal = List<MarketplaceListing>.of(_seedListings);

  final SupabaseClient? _client;
  final bool _localOnly;
  final List<MarketplaceListing> _local;
  final ListingPhotoStore _photoStore;
  final http.Client? _http;
  final AppRuntimeConfigLoader _configLoader;
  final String? Function() _tokenProvider;

  ListingPhotoStore get photoStore => _photoStore;

  /// How long the backend gets to answer before the direct read is tried.
  static const _apiTimeout = Duration(seconds: 20);

  /// The ads a search can show: those within [radiusKm] of [center], whatever
  /// their country (near a border the ads across it count too; each one
  /// carries its seller's country). The radius must be between
  /// [marketplaceMinRadiusKm] and [marketplaceMaxRadiusKm]
  /// ([InvalidListingRadiusException] otherwise) - there is no unlimited search.
  /// In production the backend answers (`GET /marketplace/listings`, which
  /// enforces the same rules): the table is never read directly for other
  /// people's ads, so when the backend cannot be asked the search fails
  /// ([ListingBackendUnavailableException]). Without any backend or database
  /// (demo, tests) the local list answers. The result is a candidate set:
  /// `applyListingFilter` makes the exact cut.
  Future<List<MarketplaceListing>> loadNearbyListings({
    required Coordinates center,
    required double radiusKm,
  }) async {
    if (radiusKm.isNaN || radiusKm < marketplaceMinRadiusKm || radiusKm > marketplaceMaxRadiusKm) {
      throw InvalidListingRadiusException(radiusKm);
    }

    if (_localOnly) return _localNearby();

    final fromApi = await _loadNearbyFromApi(center, radiusKm);
    if (fromApi != null) return fromApi;

    if (_resolveClient() == null) return _localNearby();
    throw const ListingBackendUnavailableException();
  }

  List<MarketplaceListing> _localNearby() {
    return _local
        .where((listing) => listing.status == ListingStatus.active)
        .toList(growable: false);
  }

  /// One ad by id, through the backend (`GET /marketplace/listings/{id}`): an
  /// active ad of anyone, any ad of its author. Null when it does not exist (or
  /// is hidden from this user).
  Future<MarketplaceListing?> loadListing(String id) async {
    if (!_localOnly) {
      final result = await _callApi('GET', '/marketplace/listings/${Uri.encodeComponent(id)}');
      if (result != null) {
        if (result.statusCode == 404) return null;
        if (result.statusCode != 200) {
          throw const ListingBackendUnavailableException();
        }
        final json = jsonDecode(utf8.decode(result.bodyBytes)) as Map<String, dynamic>;
        return _parseRow(
          json['listing'] as Map<String, dynamic>,
          limited: json['limited'] == true,
        );
      }
      if (_resolveClient() != null) throw const ListingBackendUnavailableException();
    }
    for (final listing in _local) {
      if (listing.id == id && listing.status == ListingStatus.active) return listing;
    }
    return null;
  }

  /// The caller's own ads, whatever their state (`GET /marketplace/listings/mine`),
  /// with the reason when the team took one down.
  Future<List<MarketplaceListing>> loadMyListings({required String requesterId}) async {
    if (!_localOnly) {
      final response = await _callApi('GET', '/marketplace/listings/mine');
      if (response != null && response.statusCode == 200) {
        final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return _parseRows(json['listings'] as List<dynamic>? ?? const []);
      }
      if (response != null || _resolveClient() != null) {
        throw ListingBackendUnavailableException(answered: response != null);
      }
    }
    return _local.where((listing) => canManageListing(listing, requesterId)).toList();
  }

  /// Calls the backend with the user's session; null when it cannot be asked
  /// (no address or no session) or did not answer at all (network, timeout).
  Future<http.Response?> _callApi(String method, String path, {Object? body}) async {
    final baseUrl = _configLoader.load().apiBaseUrl.trim();
    final token = _tokenProvider();
    if (baseUrl.isEmpty || token == null || token.isEmpty) return null;

    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers['Authorization'] = 'Bearer $token'
      // A refusal comes back in the language of the app.
      ..headers['Accept-Language'] = AppLocaleHolder.current.languageCode;
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    try {
      final streamed = await (_http ?? http.Client()).send(request).timeout(_apiTimeout);
      return await http.Response.fromStream(streamed);
    } catch (_) {
      return null;
    }
  }

  /// Null when the backend can't be asked (no address or session) or didn't
  /// answer usefully (unreachable, not deployed yet, server error): the
  /// caller then reads the table directly. A refusal of the request itself
  /// (400/422) is not retried elsewhere.
  Future<List<MarketplaceListing>?> _loadNearbyFromApi(
    Coordinates center,
    double radiusKm,
  ) async {
    // The buyer's position in the body, never in the address of the request (the hosting
    // keeps the addresses in its request log).
    final search = {
      'latitude': center.latitude,
      'longitude': center.longitude,
      'radius_km': radiusKm,
    };
    var response = await _callApi('POST', '/marketplace/listings/nearby', body: search);
    if (response != null && (response.statusCode == 404 || response.statusCode == 405)) {
      // A backend older than this build: the old door, with the position in the address.
      final query = Uri(queryParameters: {
        for (final entry in search.entries) entry.key: '${entry.value}',
      }).query;
      response = await _callApi('GET', '/marketplace/listings?$query');
    }
    if (response == null) return null;
    if (response.statusCode == 400 || response.statusCode == 422) {
      throw InvalidListingRadiusException(radiusKm);
    }
    if (response.statusCode != 200) return null;
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final context = json['context'] as Map<String, dynamic>?;
      return _parseRows(
        json['listings'] as List<dynamic>? ?? const [],
        limited: context?['limited'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  List<MarketplaceListing> _parseRows(List<dynamic> rows, {bool limited = false}) {
    final listings = <MarketplaceListing>[];
    for (final row in rows) {
      final listing = _parseRow(row as Map<String, dynamic>, limited: limited);
      if (listing != null) listings.add(listing);
    }
    return listings;
  }

  /// The active ads this device can read without the backend: the local list
  /// (demo, tests) or, with a database, only the user's OWN ads (the database
  /// lets nobody read other people's directly). Search goes through
  /// [loadNearbyListings].
  Future<List<MarketplaceListing>> loadActiveListings() async {
    final client = _resolveClient();
    if (client == null) {
      return List<MarketplaceListing>.unmodifiable(
        _local.where((listing) => listing.status == ListingStatus.active),
      );
    }

    final response = await client.from(_table).select('*').eq('status', 'active');
    return _parseRows(response as List<dynamic>);
  }

  /// Publishes an ad. The Mercatino sells things for animals, never animals:
  /// the same rule runs here before anything is sent and, the one that decides,
  /// in the backend (`POST /marketplace/listings`), which is the only door to
  /// the table. The ad is not written to the database directly.
  ///
  /// [privateSellerDeclared]: the seller ticked "I sell as a private person"
  /// (owner decision 2026-11-09); the backend refuses the ad without it.
  /// [confirmations]: the notices whose box the seller ticked, after a
  /// [ListingConfirmationRequiredException].
  Future<void> createListing(
    MarketplaceListing listing, {
    bool privateSellerDeclared = false,
    List<ListingContentNotice> confirmations = const [],
  }) async {
    _refuseAnimals(listing);
    if (!_localOnly) {
      if (await _writeViaApi('POST', '/marketplace/listings', listing,
          privateSellerDeclared: privateSellerDeclared, confirmations: confirmations)) {
        return;
      }
      if (_resolveClient() != null) throw const ListingBackendUnavailableException();
    }
    _local.insert(0, listing);
  }

  void _refuseAnimals(MarketplaceListing listing) {
    if (offersAnimals(listing.title, listing.description)) {
      throw ListingRejectedException(appL10n.marketplaceNoAnimalsMessage);
    }
    // Public text, no contact details (the backend refuses them too).
    if (containsContactDetails(listing.title) || containsContactDetails(listing.description)) {
      throw ListingRejectedException(appL10n.marketplaceNoContactsMessage);
    }
  }

  /// The refusals the app words itself (with the reviewed texts of the app);
  /// anything else in the backend's own sentence in the app's language
  /// ([message]), or as it came from a backend too old to send one.
  String _localizedRefusal(
    String? detail, {
    List<String> words = const [],
    String? message,
  }) {
    if (detail == null) return appL10n.marketplaceSaveFailed;
    if (detail == animalPolicyBackendMessage) return appL10n.marketplaceNoAnimalsMessage;
    if (detail == contactPolicyBackendMessage) return appL10n.marketplaceNoContactsMessage;
    if (detail == medicinePolicyBackendMessage) return refusedMedicineMessage(appL10n, words);
    if (detail == 'private_seller_declaration_required') {
      return appL10n.marketplacePrivateSellerRequired;
    }
    return message ?? detail;
  }

  /// The body the backend takes to publish or edit an ad.
  Map<String, dynamic> _toApiBody(
    MarketplaceListing listing, {
    required bool privateSellerDeclared,
    required List<ListingContentNotice> confirmations,
  }) =>
      {
        'title': listing.title,
        'description': listing.description,
        'category': categoryToWire(listing.category),
        'condition': _conditionToString(listing.condition),
        'price_cents': listing.priceCents,
        'photo_urls': listing.photoUrls,
        'target_species': listing.species.map(speciesToWire).toList(),
        'latitude': listing.location.latitude,
        'longitude': listing.location.longitude,
        'city_label': listing.cityLabel,
        'country': listing.country,
        'private_seller_declared': privateSellerDeclared,
        'content_confirmations': confirmations.map((notice) => notice.wire).toList(),
      };

  /// True once the backend took the ad; false when it cannot be asked (no
  /// address or session). A refusal of the content is a
  /// [ListingRejectedException] carrying the backend's own message.
  Future<bool> _writeViaApi(
    String method,
    String path,
    MarketplaceListing listing, {
    required bool privateSellerDeclared,
    required List<ListingContentNotice> confirmations,
  }) async {
    final response = await _callApi(
      method,
      path,
      body: _toApiBody(
        listing,
        privateSellerDeclared: privateSellerDeclared,
        confirmations: confirmations,
      ),
    );
    if (response == null) return false;
    if (response.statusCode == 200) return true;
    if (handleSubscriptionRequired(response.statusCode)) {
      throw ListingRejectedException(appL10n.billingActionNeedsPlan);
    }
    if (response.statusCode == 403) {
      MarketplaceRestriction? restriction;
      try {
        restriction = MarketplaceRestriction.fromJson(
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
        );
      } catch (_) {}
      if (restriction != null) throw ListingRejectedException(restriction.message());
    }
    if (response.statusCode == 400) {
      String? detail;
      ListingConfirmationRequiredException? confirmation;
      var words = const <String>[];
      String? message;
      try {
        final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        detail = body['detail'] as String?;
        message = body['message'] as String?;
        if (body['code'] == photoRefusedCode) detail = null;
        confirmation = ListingConfirmationRequiredException.fromJson(body);
        final terms = body['terms'];
        if (terms is List<dynamic>) words = terms.map((term) => term.toString()).toList();
      } catch (_) {}
      if (confirmation != null) throw confirmation;
      throw ListingRejectedException(
        _localizedRefusal(detail, words: words, message: message),
      );
    }
    throw const ListingBackendUnavailableException();
  }

  /// Reports an ad through the backend (`POST /marketplace/listings/{id}/report`),
  /// the one door: the plan check and the removal after three reporters are
  /// decided there. Returns the ad as the backend now has it, or null when the
  /// backend cannot be asked (demo, tests: the caller keeps its local path).
  Future<MarketplaceListing?> reportListing(MarketplaceListing listing, String reason) async {
    if (_localOnly) return null;
    final path = '/marketplace/listings/${Uri.encodeComponent(listing.id)}/report';
    final response = await _callApi('POST', path, body: {'reason': reason});
    if (response == null) return null;
    if (handleSubscriptionRequired(response.statusCode)) {
      throw ListingRejectedException(appL10n.billingActionNeedsPlan);
    }
    // Gone, or no longer open to others: the same answer as reading it.
    if (response.statusCode == 404) {
      throw ListingRejectedException(appL10n.marketplaceListingGone);
    }
    if (response.statusCode != 200) {
      throw const ListingBackendUnavailableException();
    }
    // The backend does not tell the reporter the ad's count or state: what the
    // reporter sees stays as it was until the list is read again.
    return listing;
  }

  /// Author only. The `owner_id` filter plus `.select()` turn an RLS
  /// refusal (which Postgres reports as "0 rows" rather than an error) into
  /// a visible [ListingPermissionException].
  Future<void> updateListing(
    MarketplaceListing listing, {
    required String requesterId,
    bool privateSellerDeclared = false,
    List<ListingContentNotice> confirmations = const [],
  }) async {
    _refuseAnimals(listing);
    if (!_localOnly && canManageListing(listing, requesterId)) {
      final path = '/marketplace/listings/${Uri.encodeComponent(listing.id)}';
      if (await _writeViaApi('PUT', path, listing,
          privateSellerDeclared: privateSellerDeclared, confirmations: confirmations)) {
        return;
      }
      if (_resolveClient() != null) throw const ListingBackendUnavailableException();
    }
    final client = _localOnly ? null : _resolveClient();
    if (client == null) {
      final index = _local.indexWhere((item) => item.id == listing.id);
      // The stored copy decides ownership, not the one the caller hands in.
      if (index == -1 || !canManageListing(_local[index], requesterId)) {
        throw const ListingPermissionException();
      }
      _local[index] = listing;
      return;
    }

    // A real database without the backend: ads are only written through it.
    throw canManageListing(listing, requesterId)
        ? const ListingBackendUnavailableException()
        : const ListingPermissionException();
  }

  /// Author only; the listing's photos go too. The backend deletes them: they are where
  /// no account can write (K23).
  Future<void> deleteListing(MarketplaceListing listing, {required String requesterId}) async {
    if (!_localOnly && canManageListing(listing, requesterId)) {
      final response =
          await _callApi('DELETE', '/marketplace/listings/${Uri.encodeComponent(listing.id)}');
      if (response != null) {
        if (response.statusCode == 200) return;
        if (response.statusCode == 404) throw const ListingPermissionException();
        // 405: a backend older than the route. Anything else is a refusal.
        if (response.statusCode != 405) throw const ListingBackendUnavailableException();
      }
    }
    final client = _resolveClient();
    if (client == null) {
      final index = _local.indexWhere((item) => item.id == listing.id);
      if (index == -1 || !canManageListing(_local[index], requesterId)) {
        throw const ListingPermissionException();
      }
      final removed = _local.removeAt(index);
      await _photoStore.remove(removed.photoUrls);
      return;
    }

    if (!canManageListing(listing, requesterId)) throw const ListingPermissionException();
    final deleted = await client
        .from(_table)
        .delete()
        .eq('id', listing.id)
        .eq('owner_id', requesterId)
        .select('id');
    if ((deleted as List<dynamic>).isEmpty) throw const ListingPermissionException();
    await _photoStore.remove(listing.photoUrls);
  }

  /// Report count/auto-removal after a report (ListingReportService). Local
  /// only: on Supabase a reporter can't update someone else's row, and the
  /// on_marketplace_listing_report_insert trigger already does it there.
  void applyModerationResult(MarketplaceListing listing) {
    if (_resolveClient() != null) return;
    final index = _local.indexWhere((item) => item.id == listing.id);
    if (index == -1) {
      _local.insert(0, listing);
    } else {
      _local[index] = listing;
    }
  }

  /// A [limited] row is what the backend sends an owner without a plan: only
  /// the first look, so the fields it leaves out take placeholder values and
  /// the ad is marked [MarketplaceListing.isLimited].
  MarketplaceListing? _parseRow(Map<String, dynamic> row, {bool limited = false}) {
    if (limited) return _parseLimitedRow(row);
    final category = categoryFromWire(row['category'] as String?);
    final condition = _conditionFromString(row['condition'] as String?);
    final status = _statusFromString(row['status'] as String?);
    final latitude = (row['latitude'] as num?)?.toDouble();
    final longitude = (row['longitude'] as num?)?.toDouble();
    final createdAt = DateTime.tryParse((row['created_at'] ?? '').toString());
    final updatedAt = DateTime.tryParse((row['updated_at'] ?? '').toString());
    if (category == null ||
        condition == null ||
        status == null ||
        latitude == null ||
        longitude == null ||
        createdAt == null ||
        updatedAt == null) {
      return null;
    }

    return MarketplaceListing(
      id: (row['id'] ?? '').toString(),
      ownerId: (row['owner_id'] ?? '').toString(),
      title: (row['title'] ?? '').toString(),
      description: row['description'] as String?,
      category: category,
      condition: condition,
      priceCents: (row['price_cents'] as num?)?.toInt(),
      photoUrls:
          (row['photo_urls'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      // Missing until scripts/setup/marketplace_v2.sql has run: no species.
      species: (row['target_species'] as List<dynamic>?)
              ?.map((e) => speciesFromWire(e?.toString()))
              .whereType<ListingSpecies>()
              .toList() ??
          const [],
      location: Coordinates(latitude: latitude, longitude: longitude),
      cityLabel: row['city_label'] as String?,
      // Missing until scripts/setup/marketplace_country.sql has run: Italian.
      country: ((row['country'] as String?)?.trim().isNotEmpty ?? false)
          ? (row['country'] as String).trim().toUpperCase()
          : 'IT',
      status: status,
      reportCount: (row['report_count'] as num?)?.toInt() ?? 0,
      createdAt: createdAt,
      updatedAt: updatedAt,
      removal: ListingRemoval.fromJson(row['removal']),
    );
  }

  MarketplaceListing? _parseLimitedRow(Map<String, dynamic> row) {
    final id = (row['id'] ?? '').toString();
    if (id.isEmpty) return null;
    final distanceKm = (row['distance_km'] as num?)?.toDouble();
    final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return MarketplaceListing(
      id: id,
      ownerId: '',
      title: (row['title'] ?? '').toString(),
      category: ListingCategory.other,
      condition: ListingCondition.good,
      priceCents: (row['price_cents'] as num?)?.toInt(),
      photoUrls:
          (row['photo_urls'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      location: const Coordinates(latitude: 0, longitude: 0),
      cityLabel: row['city_label'] as String?,
      country: ((row['country'] as String?)?.trim().isNotEmpty ?? false)
          ? (row['country'] as String).trim().toUpperCase()
          : 'IT',
      status: ListingStatus.active,
      createdAt: epoch,
      updatedAt: epoch,
      isLimited: true,
      serverDistanceMeters: distanceKm == null ? null : distanceKm * 1000,
    );
  }

  static ListingCondition? _conditionFromString(String? value) {
    switch (value) {
      case 'new':
        return ListingCondition.newItem;
      case 'like_new':
        return ListingCondition.likeNew;
      case 'good':
        return ListingCondition.good;
      case 'worn':
        return ListingCondition.worn;
      default:
        return null;
    }
  }

  static String _conditionToString(ListingCondition condition) {
    switch (condition) {
      case ListingCondition.newItem:
        return 'new';
      case ListingCondition.likeNew:
        return 'like_new';
      case ListingCondition.good:
        return 'good';
      case ListingCondition.worn:
        return 'worn';
    }
  }

  static ListingStatus? _statusFromString(String? value) {
    switch (value) {
      case 'active':
        return ListingStatus.active;
      case 'reserved':
        return ListingStatus.reserved;
      case 'sold':
        return ListingStatus.sold;
      case 'removed':
        return ListingStatus.removed;
      case 'removed_policy':
        return ListingStatus.removedPolicy;
      default:
        return null;
    }
  }

  SupabaseClient? _resolveClient() {
    if (_localOnly) return null;
    if (_client != null) return _client;

    final config = const AppRuntimeConfigLoader().load();
    if (!config.hasSupabaseCredentials) return null;

    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  // Demo-only seed, shown only when no Supabase client is configured (the
  // maps demo route, local runs with an empty SUPABASE_URL). Its position
  // is already on the ~1 km grid (listing_location.dart), not a real
  // seller's address.
  static final List<MarketplaceListing> _seedListings = [
    MarketplaceListing(
      id: 'demo-listing-cuccia',
      ownerId: 'demo-seller',
      title: appL10n.marketplaceDemoBedTitle,
      description: appL10n.marketplaceDemoBedDescription,
      category: ListingCategory.kennelsCarriers,
      condition: ListingCondition.good,
      priceCents: 1500,
      species: const [ListingSpecies.dog],
      location: const Coordinates(latitude: 45.46, longitude: 9.19),
      cityLabel: appL10n.marketplaceDemoBedArea,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    MarketplaceListing(
      id: 'demo-listing-tiragraffi',
      ownerId: 'demo-seller',
      title: appL10n.marketplaceDemoScratcherTitle,
      category: ListingCategory.toys,
      condition: ListingCondition.likeNew,
      species: const [ListingSpecies.cat],
      location: const Coordinates(latitude: 45.48, longitude: 9.21),
      cityLabel: appL10n.marketplaceDemoScratcherArea,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];
}

const _categoryWire = {
  ListingCategory.kennelsCarriers: 'kennels_carriers',
  ListingCategory.leashesCollars: 'leashes_collars',
  ListingCategory.toys: 'toys',
  ListingCategory.clothing: 'clothing',
  ListingCategory.feeding: 'feeding',
  ListingCategory.hygieneGrooming: 'hygiene_grooming',
  ListingCategory.aquariumsTerrariums: 'aquariums_terrariums',
  ListingCategory.cagesAviaries: 'cages_aviaries',
  ListingCategory.other: 'other',
};

/// Categories used before 2026-10-07, mapped to the closest current one so
/// older rows keep showing (marketplace_v2.sql also rewrites them in place).
const _legacyCategoryWire = {
  'transport_carriers': ListingCategory.kennelsCarriers,
  'food': ListingCategory.feeding,
  'grooming': ListingCategory.hygieneGrooming,
  'accessories': ListingCategory.other,
  'health_wellness': ListingCategory.other,
};

String categoryToWire(ListingCategory category) => _categoryWire[category]!;

ListingCategory? categoryFromWire(String? value) {
  for (final entry in _categoryWire.entries) {
    if (entry.value == value) return entry.key;
  }
  return _legacyCategoryWire[value];
}

const _speciesWire = {
  ListingSpecies.allSpecies: 'all',
  ListingSpecies.dog: 'dog',
  ListingSpecies.cat: 'cat',
  ListingSpecies.smallMammal: 'small_mammal',
  ListingSpecies.bird: 'bird',
  ListingSpecies.reptileAmphibian: 'reptile_amphibian',
  ListingSpecies.fish: 'fish',
  ListingSpecies.other: 'other',
};

String speciesToWire(ListingSpecies species) => _speciesWire[species]!;

ListingSpecies? speciesFromWire(String? value) {
  for (final entry in _speciesWire.entries) {
    if (entry.value == value) return entry.key;
  }
  return null;
}
