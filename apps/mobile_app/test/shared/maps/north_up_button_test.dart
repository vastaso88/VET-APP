import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/maps/north_up_button.dart';

void main() {
  final button = find.byType(FloatingActionButton);

  Future<MapController> show(WidgetTester tester, {bool still = false}) async {
    final controller = MapController();
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: Scaffold(
        body: FlutterMap(
          mapController: controller,
          options: const MapOptions(initialCenter: latlong.LatLng(45, 9), initialZoom: 12),
          children: const [NorthUpButton()],
        ),
      ),
    ));
    // flutter_map waits a moment for a second tap before it is at rest.
    await tester.pump(const Duration(milliseconds: 300));
    return controller;
  }

  testWidgets('not there with the north up; there once the map is turned', (tester) async {
    final controller = await show(tester);
    expect(button, findsNothing);
    controller.rotate(40);
    await tester.pump();
    expect(button, findsOneWidget);
    expect(find.byTooltip('Nord in alto'), findsOneWidget);
  });

  testWidgets('a tap puts the north up again, by the shorter way, and it goes', (tester) async {
    final controller = await show(tester);
    controller.rotate(350);
    await tester.pump();
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(degreesFromNorth(controller.camera.rotation), inExclusiveRange(-10, 0));
    await tester.pumpAndSettle();
    expect(controller.camera.rotation, 0);
    expect(button, findsNothing);
  });

  testWidgets('without animations it turns at once', (tester) async {
    final controller = await show(tester, still: true);
    controller.rotate(120);
    await tester.pump();
    await tester.tap(button);
    await tester.pump();
    expect(controller.camera.rotation, 0);
    expect(button, findsNothing);
  });

  test('how far from the north, by the shorter way', () {
    expect(degreesFromNorth(350), -10);
    expect(degreesFromNorth(-350), 10);
    expect(degreesFromNorth(180), 180);
    expect(degreesFromNorth(720), 0);
  });
}
