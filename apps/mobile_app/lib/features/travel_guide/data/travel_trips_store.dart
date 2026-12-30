import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/travel_card.dart';
import '../domain/travel_trip.dart';

/// The saved trips with their checklists, only on this phone (private storage): where a
/// person goes and with whom never reaches the server, a log or a crash report. Emptied
/// at sign-out (bootstrap.dart); docs/security/06.
class TravelTripsStore extends ChangeNotifier {
  TravelTripsStore._();

  static final TravelTripsStore instance = TravelTripsStore._();

  @visibleForTesting
  static const storageKey = 'vet_app.travel_trips';

  /// Beyond, the page asks to delete one.
  static const maxTrips = 30;

  List<TravelTrip> _trips = const [];
  Future<void>? _loading;
  bool _loaded = false;

  /// The latest saved first; empty until [ensureLoaded] has read the phone.
  List<TravelTrip> get trips => _trips;

  bool get full => _trips.length >= maxTrips;

  TravelTrip? byId(String id) => _trips.where((trip) => trip.id == id).firstOrNull;

  Future<void> ensureLoaded() async {
    if (!_loaded) await (_loading ??= _load());
  }

  Future<void> _load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(storageKey);
      if (raw == null) return;
      final trips = <TravelTrip>[];
      for (final item in jsonDecode(raw) as List<dynamic>) {
        try {
          trips.add(_decode(item as Map<String, dynamic>));
        } catch (_) {
          // One unreadable trip does not take the others with it.
        }
      }
      _trips = trips;
      if (trips.isNotEmpty) notifyListeners();
    } catch (_) {
      // Unreadable: no trips.
    } finally {
      _loaded = true;
    }
  }

  /// Null when there are already [maxTrips].
  Future<TravelTrip?> add({
    required String fromCode,
    required String toCode,
    required List<TripTraveller> travellers,
  }) async {
    await ensureLoaded();
    if (full) return null;
    final trip = TravelTrip(
      id: newId(),
      fromCode: fromCode,
      toCode: toCode,
      travellers: travellers,
    );
    await _write([trip, ..._trips]);
    return trip;
  }

  /// Changes the trip [id] as it is now; one already deleted stays deleted.
  Future<void> update(String id, TravelTrip Function(TravelTrip trip) change) async {
    await ensureLoaded();
    if (byId(id) == null) return;
    await _write([for (final trip in _trips) trip.id == id ? change(trip) : trip]);
  }

  Future<void> remove(String id) async {
    await ensureLoaded();
    await _write([for (final trip in _trips) if (trip.id != id) trip]);
  }

  /// Sign-out.
  Future<void> clear() async {
    await ensureLoaded();
    await _write(const []);
  }

  static int _lastId = 0;

  /// Unique on this phone, also twice in the same instant.
  static String newId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastId = now > _lastId ? now : _lastId + 1;
    return _lastId.toRadixString(36);
  }

  Future<void> _write(List<TravelTrip> trips) async {
    _trips = trips;
    notifyListeners();
    try {
      final preferences = await SharedPreferences.getInstance();
      if (trips.isEmpty) {
        await preferences.remove(storageKey);
      } else {
        await preferences.setString(storageKey, jsonEncode([for (final t in trips) _encode(t)]));
      }
    } catch (_) {
      // Best-effort, like the other small stores on the phone.
    }
  }

  static Map<String, dynamic> _encode(TravelTrip trip) => {
        'id': trip.id,
        'from': trip.fromCode,
        'to': trip.toCode,
        'name': trip.name,
        'who': [
          for (final one in trip.travellers)
            {
              'pet': one.petId,
              'name': one.name,
              'species': one.species?.wire,
              'born': one.birthDateLabel,
            },
        ],
        'done': trip.done.toList(),
        'seen': trip.seen.toList(),
        'own': [
          for (final row in trip.ownRows) {'id': row.id, 'text': row.text, 'done': row.done},
        ],
      };

  static TravelTrip _decode(Map<String, dynamic> json) => TravelTrip(
        id: json['id'] as String,
        fromCode: json['from'] as String,
        toCode: json['to'] as String,
        name: json['name'] as String,
        travellers: [
          for (final one in (json['who'] as List<dynamic>).cast<Map<String, dynamic>>())
            TripTraveller(
              petId: one['pet'] as String?,
              name: one['name'] as String?,
              birthDateLabel: one['born'] as String?,
              species:
                  TravelSpecies.values.where((s) => s.wire == one['species']).firstOrNull,
            ),
        ],
        done: (json['done'] as List<dynamic>).cast<String>().toSet(),
        seen: (json['seen'] as List<dynamic>).cast<String>().toSet(),
        ownRows: [
          for (final row in (json['own'] as List<dynamic>).cast<Map<String, dynamic>>())
            TripOwnRow(
              id: row['id'] as String,
              text: row['text'] as String,
              done: row['done'] as bool,
            ),
        ],
      );

  /// Tests: as a phone that has just started the app.
  @visibleForTesting
  void debugReset() {
    _trips = const [];
    _loading = null;
    _loaded = false;
  }
}
