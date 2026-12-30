import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show Uint8List, rootBundle;

import '../../../l10n/l10n.dart';
import '../../pets/domain/pet_models.dart';
import '../domain/did_you_know.dart';
import 'did_you_know_stores.dart';

/// The «Lo sapevi?» cards: they are inside the app, so they are there without a
/// connection too. Left out: the expired ones, those the server took back, those whose
/// route is off ([didYouKnowRoutesShown]) and those not written in the app's language.
class DidYouKnowRepository {
  DidYouKnowRepository({
    Future<String> Function()? read,
    this.seen = const DidYouKnowSeenStore(),
    this.withdrawals = const DidYouKnowWithdrawals(),
    this.clock = DateTime.now,
    Random? random,
  })  : _read = read ?? _readAsset,
        _random = random ?? Random();

  static const asset = 'assets/did_you_know/cards.json';

  /// Not `loadString`: over 50 kB it starts an isolate, for a file read in a moment.
  static Future<String> _readAsset() async =>
      utf8.decode(Uint8List.sublistView(await rootBundle.load(asset)));

  final Future<String> Function() _read;
  final DidYouKnowSeenStore seen;
  final DidYouKnowWithdrawals withdrawals;
  final DateTime Function() clock;
  final Random _random;

  Future<List<DidYouKnowCard>> load({String? language}) async {
    try {
      final json = jsonDecode(await _read()) as Map<String, dynamic>;
      final animals = json['animals'] as Map<String, dynamic>;
      final withdrawn = await withdrawals.load();
      final now = clock();
      return [
        for (final entry in json['cards'] as List)
          if (DidYouKnowCard.tryParse(
                entry,
                animals,
                language ?? AppLocaleHolder.current.languageCode,
              )
              case final card?)
            if (didYouKnowRoutesShown.contains(card.route) &&
                card.isValidOn(now) &&
                !withdrawn.covers(card))
              card,
      ];
    } catch (_) {
      return const [];
    }
  }

  /// The cards ready to be dealt, for one page.
  Future<DidYouKnowDeck> deck() async =>
      DidYouKnowDeck(await load(), await seen.load(), seen, _random);
}

/// The cards in memory with those already seen, so that a page can take the next ones at once.
class DidYouKnowDeck {
  DidYouKnowDeck(this._cards, List<String> seen, this._store, this._random)
      : _seen = List.of(seen);

  final List<DidYouKnowCard> _cards;
  final DidYouKnowSeenStore _store;
  final Random _random;
  List<String> _seen;

  /// [count] cards on the animals of [categories]; from now on they count as seen: to be
  /// asked once per load or refresh, never while building.
  List<DidYouKnowCard> next({
    required Iterable<String> categories,
    required List<PetProfile> pets,
    required int count,
  }) {
    final picked = pickDidYouKnow(
      cards: [
        for (final category in categories)
          ...didYouKnowFor(cards: _cards, pets: pets, category: category),
      ]..shuffle(_random),
      seen: _seen,
      count: count,
    );
    final ids = [for (final card in picked) card.id];
    _seen = [..._seen.where((id) => !ids.contains(id)), ...ids];
    unawaited(_store.add(ids));
    return picked;
  }
}
