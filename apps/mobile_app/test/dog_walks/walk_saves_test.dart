import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/dog_walks/data/active_walk_controller.dart';
import 'package:vet_app_mobile/features/dog_walks/data/active_walk_recovery_store.dart';
import 'package:vet_app_mobile/features/dog_walks/data/dog_walks_repository.dart';
import 'package:vet_app_mobile/features/dog_walks/domain/walk_session.dart';

/// 30 Dec 2026: the whole route was written at every GPS fix, one write over the other,
/// until the database stopped answering and the photos of the walk did not load.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  WalkSession walk(String id, {double metres = 100, WalkStatus status = WalkStatus.inProgress}) =>
      WalkSession(
        id: id,
        ownerId: 'owner-saves',
        petId: 'pet-1',
        startedAt: DateTime(2026, 12, 30, 18),
        distanceMeters: metres,
        status: status,
      );

  test('a walk under way is sent once a minute, not at every fix', () async {
    var now = DateTime(2026, 12, 30, 18);
    final sent = <double>[];
    final repository = DogWalksRepository(
      now: () => now,
      writeRow: (row) async => sent.add(row['distance_meters'] as double),
    );
    for (var fix = 0; fix < 41; fix++) {
      await repository.saveProgress(walk('paced', metres: fix * 5));
      now = now.add(const Duration(seconds: 3));
    }
    expect(sent, [0, 100, 200], reason: 'two minutes of fixes');
  });

  test('never two writes of the same walk at once, and the last one is the finished walk',
      () async {
    var now = DateTime(2026, 12, 30, 18);
    final slow = Completer<void>();
    final sent = <String>[];
    final repository = DogWalksRepository(
      now: () => now,
      writeRow: (row) async {
        sent.add(row['status'] as String);
        if (sent.length == 1) await slow.future;
      },
    );
    unawaited(repository.saveProgress(walk('turns')));
    now = now.add(const Duration(minutes: 5));
    await repository.saveProgress(walk('turns', metres: 200));
    final finished = repository.saveWalk(walk('turns', metres: 300, status: WalkStatus.completed));
    await pumpEventQueue();
    expect(sent, ['in_progress']);
    slow.complete();
    expect(await finished, isTrue);
    expect(sent, ['in_progress', 'completed']);
  });

  test('a finished walk the account did not get stays on the phone and is sent again', () async {
    var working = true;
    final sent = <String>[];
    final repository = DogWalksRepository(writeRow: (row) async {
      if (!working) throw StateError('no answer');
      sent.add(row['status'] as String);
    });
    const store = ActiveWalkRecoveryStore();
    final controller = ActiveWalkController(repository: repository);
    await controller.start(
        ownerId: 'owner-saves', petId: 'pet-1', positionStream: const Stream.empty());
    working = false;
    await controller.stop();
    expect((await store.loadUnsent())?.id, controller.walk!.id);
    expect(await store.load(), isNull, reason: 'it is not a walk to resume');

    await controller.sendUnsentWalk('someone-else');
    await controller.sendUnsentWalk('owner-saves');
    expect(await store.loadUnsent(), isNotNull);

    working = true;
    await controller.sendUnsentWalk('owner-saves');
    expect(sent, ['in_progress', 'completed']);
    await pumpEventQueue();
    expect(await store.loadUnsent(), isNull);
  });

  test('deleted by the owner, it is not sent again', () async {
    const store = ActiveWalkRecoveryStore();
    await store.save(walk('gone', status: WalkStatus.completed));
    await DogWalksRepository().deleteWalk('owner-saves', 'gone');
    await pumpEventQueue();
    expect(await store.loadUnsent(), isNull);
  });
}
