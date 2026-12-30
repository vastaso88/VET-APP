import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/router/app_router.dart';
import 'package:vet_app_mobile/app/shell/home_shell_page.dart';
import 'package:vet_app_mobile/app/shell/shell_bottom_bar.dart';

/// The pages lost the room of the phone's own bar twice: an empty band above ours
/// (seen on the emulator, 25 Dec).
void main() {
  Future<void> open(WidgetTester tester, Size size, double phoneBar) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding(top: 24, bottom: phoneBar);
    tester.view.viewPadding = FakeViewPadding(top: 24, bottom: phoneBar);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: AppRouter.navigatorKey,
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: const HomeShellPage(),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  // Gestures and the three buttons.
  for (final phoneBar in [24.0, 48.0]) {
    testWidgets('phone bar of $phoneBar: the page ends where our bar begins', (tester) async {
      await open(tester, const Size(411, 914), phoneBar);
      final page = tester.getRect(find.byType(IndexedStack).first);
      final bar = tester.getRect(find.byType(ShellBottomBar));
      expect(page.bottom, moreOrLessEquals(bar.top, epsilon: 0.5));
      expect(bar.bottom, 914);
    });
  }

  testWidgets('wide window, no bar of ours: the page stays above the phone bar', (tester) async {
    await open(tester, const Size(1100, 800), 24);
    expect(find.byType(ShellBottomBar), findsNothing);
    expect(tester.getRect(find.byType(IndexedStack).first).bottom, lessThanOrEqualTo(800 - 24));
  });
}
