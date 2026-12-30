import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/phone_surfaces/data/phone_surfaces_sync.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';

const _pet = PetProfile(
  id: 'pet-1',
  name: 'Luna',
  species: 'Gatto',
  breed: '',
  birthDateLabel: '',
  sex: '',
  weightLabel: '',
  medicalNote: '',
  healthBadge: '',
  nextVisitLabel: '',
  avatarEmoji: '',
  accentColor: Colors.blue,
  identityColor: Colors.blue,
);

void main() {
  final now = DateTime(2026, 12, 24, 15);
  late Map<String, String?> phone;
  late List<String> redrawn;
  late bool signedIn;
  late Future<List<ReminderEntry>> Function() load;

  PhoneSurfacesSync sync({Future<void> Function(String)? redraw}) => PhoneSurfacesSync(
        save: (key, value) async => value == null ? phone.remove(key) : phone[key] = value,
        redraw: redraw ?? (provider) async => redrawn.add(provider),
        loadReminders: () => load(),
        loadPets: () async => [_pet],
        loadAnswers: () async => const [],
        isSignedIn: () => signedIn,
        now: () => now,
      );

  setUp(() {
    phone = {};
    redrawn = [];
    signedIn = true;
    load = () async => [
          ReminderEntry(
            id: 'r1',
            petName: 'Luna',
            petId: 'pet-1',
            title: 'Antiparassitario',
            kind: EventKind.spot,
            dueAt: DateTime(2026, 12, 24, 18, 30),
          ),
        ];
  });

  test('writes the scenes and the coming reminders, then redraws; again only when they change',
      () async {
    final surfaces = sync();
    await surfaces.refresh();
    expect(phone[sceneTableKey], startsWith('2026-12-24:christmas'));
    expect((jsonDecode(phone[todayPlanKey]!) as Map)['days'], contains('2026-12-24'));
    expect(redrawn, phoneWidgetProviders);

    await surfaces.refresh();
    expect(redrawn, hasLength(2), reason: 'nothing new to draw');
  });

  test('sign-out leaves no reminder on the phone and redraws', () async {
    final surfaces = sync();
    await surfaces.refresh();
    redrawn.clear();
    signedIn = false;
    await surfaces.clear();
    expect(phone.keys, [sceneTableKey]);
    expect(phone.values.join(), isNot(contains('Antiparassitario')));
    expect(redrawn, phoneWidgetProviders);
  });

  test('what was being read for the account that left is thrown away', () async {
    final slow = Completer<List<ReminderEntry>>();
    final reminders = await load();
    load = () => slow.future;
    final surfaces = sync();
    final refreshing = surfaces.refresh();
    await Future<void>.delayed(Duration.zero);
    // Signed out, and someone else signs in before the reading ends.
    final clearing = surfaces.clear();
    slow.complete(reminders);
    await Future.wait([refreshing, clearing]);
    expect(phone, isNot(contains(todayPlanKey)));
  });

  test('a late refresh writes nothing back, even while the account is still in memory', () async {
    // isSignedIn stays true: an expired session, or a server that has not answered yet.
    final surfaces = sync();
    await surfaces.refresh();
    await surfaces.clear();
    await surfaces.refresh();
    expect(phone.keys, [sceneTableKey]);

    surfaces.signedIn();
    await surfaces.refresh();
    expect(phone, contains(todayPlanKey), reason: 'the next sign-in fills it again');
  });

  test('signed out from the start: no plan, but the seasons go on', () async {
    signedIn = false;
    await sync().refresh();
    expect(phone.keys, [sceneTableKey]);
  });

  test('reminders that cannot be read leave the widget as it is', () async {
    final surfaces = sync();
    await surfaces.refresh();
    final before = phone[todayPlanKey];
    load = () async => throw ReminderSyncException('offline');
    await surfaces.refresh();
    expect(phone[todayPlanKey], before);
  });

  test('one widget that cannot be drawn does not stop the other', () async {
    await sync(
      redraw: (provider) async {
        redrawn.add(provider);
        throw Exception('no such widget');
      },
    ).refresh();
    expect(redrawn, phoneWidgetProviders);
  });
}
