import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vet_app_mobile/features/billing/data/plan_access_refusal.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/presentation/pet_create_refused_message.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

/// A new pet that the plan refuses is a definitive refusal, never a network
/// failure: nothing stays on the phone and nothing is retried. Synthetic data.
const _pt403 = PostgrestException(
  message: 'plan_limit_reached',
  code: 'PT403',
  details: 'pets',
  hint: '2',
);

Future<void> _createPet() => PetDemoStore.instance.create(
      name: 'Moka',
      species: 'Cane',
      breed: null,
      birthDate: null,
      sex: 'Femmina',
      identityColor: Colors.green,
    );

void main() {
  final it = lookupAppLocalizations(const Locale('it'));

  setUp(PetDemoStore.instance.reset);
  tearDown(() => PetDemoStore.instance.debugUpsertRow = null);

  group('direct Supabase write refused with PT403', () {
    test('the pet is not kept: not listed, not unsynced, no retry', () async {
      final store = PetDemoStore.instance;
      var writes = 0;
      store.debugUpsertRow = (row) async {
        writes++;
        throw _pt403;
      };

      await expectLater(
        _createPet(),
        throwsA(isA<PetCreateRefused>().having(
          (e) => e.refusal.limit,
          'limit',
          2,
        )),
      );

      expect(store.list(), isEmpty, reason: 'nothing is kept locally');
      expect(store.list().any((p) => store.isUnsynced(p.id)), isFalse);
      expect(writes, 1, reason: 'no retry of a definitive refusal');
    });

    test('an existing pet stays; only the refused one goes', () async {
      final store = PetDemoStore.instance;
      store.debugUpsertRow = (row) async {};
      await _createPet();
      expect(store.list(), hasLength(1));
      store.debugUpsertRow = (row) async => throw _pt403;

      await expectLater(_createPet(), throwsA(isA<PetCreateRefused>()));

      expect(store.list(), hasLength(1));
    });

    test('a real network failure still keeps the pet, flagged', () async {
      final store = PetDemoStore.instance;
      store.debugUpsertRow = (row) async => throw Exception('socket');

      await _createPet();

      expect(store.list(), hasLength(1));
      expect(store.isUnsynced(store.list().single.id), isTrue);
    });
  });

  group('backend answer 403 plan_limit_reached', () {
    test('is recognised with its number and is a plan refusal, not a network error', () {
      final refusal = planRefusalFromHttp(
        403,
        '{"code":"plan_limit_reached","kind":"pets","limit":2}',
      );

      expect(refusal, isNotNull);
      expect(refusal!.kind, PlanRefusalKind.planLimitReached);
      expect(refusal.limit, 2);
      expect(refusal.limitKind, 'pets');
    });
  });

  group('the message', () {
    test('carries the number and the next plan (from the HTTP answer)', () {
      final refusal = planRefusalFromHttp(
        403,
        '{"code":"plan_limit_reached","kind":"pets","limit":2}',
      )!;

      final text = petCreateRefusedText(
        it,
        refusal,
        planLimit: () => (limit: 2, upgradePlan: 'Pro'),
      );

      expect(text, contains('2'));
      expect(text, contains('Pro'));
      expect(text, contains('non è stato creato'));
    });

    test('carries the number from the PT403 hint; no next plan on Ultra', () {
      final refusal = planRefusalFromError(_pt403)!;

      final text = petCreateRefusedText(
        it,
        refusal,
        planLimit: () => (limit: null, upgradePlan: null),
      );

      expect(text, contains('2'));
      expect(text, isNot(contains('Pro')));
    });

    test('falls back to the plan limits already read when the answer has no number', () {
      const refusal = PlanAccessRefusal(PlanRefusalKind.planLimitReached, limitKind: 'pets');

      final text = petCreateRefusedText(
        it,
        refusal,
        planLimit: () => (limit: 5, upgradePlan: 'Ultra'),
      );

      expect(text, contains('5'));
      expect(text, contains('Ultra'));
    });

    for (final language in ['it', 'en', 'es', 'de', 'fr']) {
      test('exists with its values in $language', () {
        final l10n = lookupAppLocalizations(Locale(language));
        expect(l10n.petsCreateRefusedLimitFull(3), contains('3'));
        final upgrade = l10n.petsCreateRefusedLimitUpgrade(3, 'Pro');
        expect(upgrade, contains('3'));
        expect(upgrade, contains('Pro'));
      });
    }
  });
}
