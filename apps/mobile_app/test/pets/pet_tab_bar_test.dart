import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/atoms/island_icon.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_tab_bar.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

final _l10n = lookupAppLocalizations(const Locale('it'));
final _tabs = <PetTab>[
  (name: _l10n.petsDetailTabReminders, art: IslandIcon.calendar),
  (name: _l10n.petsDetailTabChat, art: IslandIcon.chat),
  (name: _l10n.petsDetailTabRecords, art: IslandIcon.med),
  (name: _l10n.petsDetailTabMonitoring, art: IslandIcon.scale),
  (name: _l10n.petsDetailTabWalks, art: IslandIcon.walk),
];

Future<TabController> _pump(WidgetTester tester,
    {int count = 5, double width = 320, double text = 1}) async {
  tester.view.physicalSize = Size(width, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = TabController(length: count, vsync: tester);
  addTearDown(controller.dispose);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('it'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
      child: child!,
    ),
    home: Scaffold(
      body: RepaintBoundary(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: PetTabBar(controller: controller, tabs: _tabs.take(count).toList()),
        ),
      ),
    ),
  ));
  return controller;
}

void main() {
  for (final count in [3, 4, 5]) {
    for (final text in [1.0, 2.0]) {
      testWidgets('$count tabs, text $text: one row across a small phone', (tester) async {
        await _pump(tester, count: count, text: text);
        final cells = [
          for (final cell in find.byType(InkWell).evaluate())
            tester.getRect(find.byWidget(cell.widget)),
        ];
        expect(cells, hasLength(count));
        expect({for (final cell in cells) cell.top}, hasLength(1));
        expect((cells.first.left, cells.last.right), (16, 304));
        for (final cell in cells) {
          expect(cell.width, greaterThanOrEqualTo(48));
          expect(cell.height, greaterThanOrEqualTo(48));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a tap opens that tab; its name is read aloud and shown by holding', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await _pump(tester);
    final scale = find.bySemanticsLabel(_l10n.petsDetailTabMonitoring);
    await tester.tap(scale);
    await tester.pumpAndSettle();
    expect(controller.index, 3);
    expect(tester.getSemantics(scale), isSemantics(isSelected: true, hint: 'Scheda 4 di 5'));
    expect(tester.getSemantics(find.bySemanticsLabel(_l10n.petsDetailTabChat)),
        isSemantics(isSelected: false));

    await tester.longPress(scale);
    await tester.pumpAndSettle();
    expect(find.text(_l10n.petsDetailTabMonitoring), findsOneWidget);
    handle.dispose();
  });

  testWidgets('by night the drawings stand on paper, by day on the page', (tester) async {
    addTearDown(() => AppColors.use(AppPalette.light));
    await _pump(tester);
    expect(find.byType(IslandIconDisc), findsNothing);
    AppColors.use(AppPalette.dark);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester);
    expect(find.byType(IslandIconDisc), findsNWidgets(5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('photograph', (tester) async {
    await _pump(tester, width: 390);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.ancestor(of: find.byType(PetTabBar), matching: find.byType(RepaintBoundary)).first);
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('${Platform.environment['TABS_PHOTO']}').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }, skip: Platform.environment['TABS_PHOTO'] == null);
}
