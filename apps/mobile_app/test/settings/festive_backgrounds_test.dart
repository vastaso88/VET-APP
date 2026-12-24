import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/phone_palette.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/settings/data/festive_backgrounds_store.dart';

/// Reads the scene in build() under a const parent.
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) =>
      Text(AppColors.scene.scene.name, textDirection: TextDirection.ltr);
}

void main() {
  final store = FestiveBackgroundsStore.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await store.clear();
  });
  tearDown(() => AppColors.use(AppPalette.light));

  test('on from the start, kept on the phone, back to on at sign-out', () async {
    expect(store.enabled, isTrue);
    await store.update(enabled: false);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(FestiveBackgroundsStore.storageKey), isFalse);
    await store.clear();
    expect(store.enabled, isTrue);
    expect(preferences.containsKey(FestiveBackgroundsStore.storageKey), isFalse);
  });

  testWidgets('the switch changes the scene at once, the season stays', (tester) async {
    await tester.pumpWidget(PhonePalette(
      clock: () => DateTime(2026, 12, 24, 15, 40),
      builder: (_) => const _Probe(),
    ));
    expect(find.text('christmas'), findsOneWidget);
    await store.update(enabled: false);
    await tester.pump();
    expect(find.text('winter'), findsOneWidget);
    await store.update(enabled: true);
    await tester.pump();
    expect(find.text('christmas'), findsOneWidget);
  });

  testWidgets('with the app left open the scene moves on at midnight', (tester) async {
    var now = DateTime(2026, 12, 30, 23, 59);
    await tester.pumpWidget(PhonePalette(clock: () => now, builder: (_) => const _Probe()));
    expect(find.text('christmas'), findsOneWidget);
    now = DateTime(2026, 12, 31, 0, 0, 1);
    await tester.pump(const Duration(minutes: 2));
    expect(find.text('newYear'), findsOneWidget);
  });
}
