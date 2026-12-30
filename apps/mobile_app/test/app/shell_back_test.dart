import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/router/app_router.dart';
import 'package:vet_app_mobile/app/shell/home_shell_page.dart';

/// Emulator, 25 Dec: the back gesture at the second step of a new animal closed the page with
/// everything written. The shell asks the page first.
void main() {
  Future<NavigatorState> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(411, 914);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: AppRouter.navigatorKey,
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: const HomeShellPage(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    return tester.state<NavigatorState>(
      find.descendant(of: find.byType(IndexedStack).first, matching: find.byType(Navigator)).first,
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('a page with a step to go back to keeps the gesture for itself', (tester) async {
    final tab = await open(tester);
    var asked = 0;
    tab.push(
      MaterialPageRoute<void>(
        builder: (_) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) => asked++,
          child: const Scaffold(body: Text('second step')),
        ),
      ),
    );
    await settle(tester);

    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(asked, 1);
    expect(find.text('second step'), findsOneWidget);
  });

  testWidgets('any other page closes', (tester) async {
    final tab = await open(tester);
    tab.push(
      MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('a page'))),
    );
    await settle(tester);
    expect(find.text('a page'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(find.text('a page'), findsNothing);
    expect(find.byType(HomeShellPage), findsOneWidget);
  });
}
