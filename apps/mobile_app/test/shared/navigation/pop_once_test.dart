import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/shared/navigation/pop_once.dart';

void main() {
  testWidgets('two quick taps close the sheet, not the page under it', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(navigatorKey: navigator, home: const Text('elenco')));
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => TextButton(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            builder: (sheet) => TextButton(
              onPressed: () => popOnce(sheet),
              child: const Text('salva'),
            ),
          ),
          child: const Text('scheda'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('scheda'));
    await tester.pumpAndSettle();

    final save = tester.widget<TextButton>(find.widgetWithText(TextButton, 'salva')).onPressed!;
    save();
    save();
    await tester.pumpAndSettle();

    expect(find.text('salva'), findsNothing);
    expect(find.text('scheda'), findsOneWidget);
  });
}
