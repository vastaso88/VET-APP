import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/pets/data/birthday_greetings_store.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/birthday/birthday_cake.dart';
import 'package:vet_app_mobile/features/pets/presentation/birthday/birthday_party.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

final _today = DateTime(2027, 5, 9, 10);

PetProfile _pet(String id, String name, {String birth = '9 mag 2021', bool memorial = false}) =>
    PetProfile(
      id: id,
      name: name,
      species: 'Coniglio',
      breed: 'Ariete',
      birthDateLabel: birth,
      sex: 'Femmina',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: name[0],
      accentColor: PetDemoStore.optionForSpecies('Coniglio').accentColor,
      identityColor: AppIdentityColors.palette.first,
      isMemorial: memorial,
    );

/// With a folder in BIRTHDAY_PHOTOS the party is photographed as it goes.
final _folder = Platform.environment['BIRTHDAY_PHOTOS'] ?? '';

void main() {
  setUpAll(() async {
    await loadBundledAppFonts();
    await initializeDateFormatting('it');
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => PetDemoStore.instance.reset());

  Future<void> have(List<PetProfile> pets) async {
    final store = PetDemoStore.instance..reset();
    store
      ..debugOwnerId = (() => 'owner')
      ..debugFetchRows = ((_) async => [for (final pet in pets) store.petToRow(pet, 'owner')]);
    await store.ensureHydrated();
  }

  Widget app(Widget home, {bool still = false, double text = 1, GlobalKey? frame}) =>
      RepaintBoundary(
        key: frame,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.of(AppColors.palette),
          locale: const Locale('it'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: still, textScaler: TextScaler.linear(text)),
            child: child!,
          ),
          home: home,
        ),
      );

  void phone(WidgetTester tester, {Size size = const Size(390, 844)}) {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  test('greeted once a day, the living whose birthday is today', () async {
    await have([
      _pet('a', 'Moka'),
      _pet('b', 'Luna', birth: '10 mag 2021'),
      _pet('c', 'Dante', memorial: true),
      _pet('d', 'Kiwi'),
    ]);
    Future<List<String>> names() async =>
        [for (final pet in await birthdaysToGreet(_today)) pet.name];

    expect(await names(), ['Moka', 'Kiwi']);
    await const BirthdayGreetingsStore().remember(['a'], _today);
    expect(await names(), ['Kiwi']);
    await const BirthdayGreetingsStore().remember(['d'], _today);
    expect(await names(), isEmpty);
    // A year later it is a birthday again; the day after, nobody's but Luna's.
    expect((await birthdaysToGreet(DateTime(2028, 5, 9))).length, 2);
    expect((await birthdaysToGreet(DateTime(2027, 5, 10))).single.name, 'Luna');
    await const BirthdayGreetingsStore().clear();
    expect(await names(), ['Moka', 'Kiwi']);
  });

  testWidgets('the party of two animals, one page each, then it closes', (tester) async {
    phone(tester);
    await tester.pumpWidget(app(Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => showBirthdayParty(
              context, [_pet('a', 'Moka'), _pet('d', 'Kiwi', birth: '9 mag 2026')], _today),
          child: const Text('apri'),
        ),
      ),
    )));
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Buon compleanno, Moka!'), findsOneWidget);
    expect(find.text('Oggi compie 6 anni.'), findsOneWidget);
    expect(await const BirthdayGreetingsStore().greetedOn(_today), {'a', 'd'});

    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Buon compleanno, Kiwi!'), findsOneWidget);
    expect(find.text('Oggi compie 1 anno.'), findsOneWidget);
    await tester.tap(find.text('Chiudi'));
    await tester.pumpAndSettle();
    expect(find.byType(BirthdayParty), findsNothing);
  });

  testWidgets('with «reduce motion» nothing moves', (tester) async {
    phone(tester);
    await tester
        .pumpWidget(app(BirthdayParty(pets: [_pet('a', 'Moka')], now: _today), still: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a small phone, large text and a very long name fit', (tester) async {
    phone(tester, size: const Size(320, 568));
    await tester.pumpWidget(app(
      BirthdayParty(
        pets: [_pet('a', 'Principessa Guendalina Serafina della Collina Fiorita')],
        now: _today,
      ),
      text: 2,
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Principessa'), findsOneWidget);
    expect(tester.getRect(find.text('Chiudi')).bottom, lessThan(568));
  });

  test('the candles go out from the left, all before the end', () {
    for (var count = 1; count <= 9; count++) {
      final moments = [for (var index = 0; index < count; index++) candleOutAt(index, count)];
      expect(moments, [...moments]..sort());
      expect(moments.first, greaterThan(BirthdayParty.still));
      expect(moments.last, lessThan(.9));
    }
  });

  if (_folder.isEmpty) return;
  for (final dark in [false, true]) {
    testWidgets('photographs ${dark ? 'sera' : 'chiaro'}', (tester) async {
      phone(tester);
      AppColors.use(dark ? AppPalette.dark : AppPalette.light,
          scene: ScenePalette.of(IslandScene.birthday, dark: dark));
      addTearDown(() => AppColors.use(AppPalette.light));
      final frame = GlobalKey();
      await tester.pumpWidget(app(
          BirthdayParty(pets: [_pet('a', dark ? 'Principessa Luna' : 'Moka')], now: _today),
          frame: frame));
      for (final (index, ms) in [700, 1100, 2700, 2500].indexed) {
        await tester.pump(Duration(milliseconds: ms));
        final boundary = frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('$_folder/festa_${dark ? 'sera' : 'chiaro'}_$index.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
        });
      }
    });
  }
}
