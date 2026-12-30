import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_create_page.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';
import 'package:vet_app_mobile/shared/widgets/min_tap_target.dart';
import 'package:vet_app_mobile/shared/widgets/app_field.dart';

import '../support/fields.dart';

const _dateRequired = 'Seleziona la data di nascita.';

Widget _app(Widget home) => MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    );

/// The creation page on a phone-sized screen, where a long step scrolls.
Future<void> _openWizard(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 700);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    _app(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PetCreatePage()),
              ),
              child: const Text('apri'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('apri'));
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester) =>
    _tapVisible(tester, find.text('Prosegui'));

Future<void> _nameStep(WidgetTester tester, String name) async {
  await tester.enterText(fieldNamed('Nome'), name);
  await _tapVisible(tester, find.text('Maschio'));
  await _next(tester);
}

Future<void> _canaryToGeneralStep(WidgetTester tester) async {
  await _openWizard(tester);
  await tester.tap(find.text('Uccello'));
  await tester.pumpAndSettle();
  await _tapVisible(tester, find.text('Seleziona una specie'));
  await tester.enterText(find.byType(TextField).last, 'Canarino');
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, 'Canarino'));
  await tester.pumpAndSettle();
  await _next(tester);
  await _nameStep(tester, 'Titti');
  expect(find.text('Informazioni generali'), findsOneWidget);
}

Rect _pageRect(WidgetTester tester, Finder field) => tester.getRect(
      find
          .ancestor(of: field, matching: find.byType(SingleChildScrollView))
          .first,
    );

bool _hasFocus(WidgetTester tester, Finder field) => tester
    .widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)))
    .focusNode
    .hasFocus;

void main() {
  setUp(() => PetDemoStore.instance.reset());

  group('«Prosegui» with a missing birth date', () {
    testWidgets('scrolls to the date, focuses it and reads the message',
        (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: true);
      addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await _canaryToGeneralStep(tester);

      final date = fieldNamed('Data di nascita');
      await tester.ensureVisible(find.text('Prosegui'));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(date).bottom,
        lessThanOrEqualTo(_pageRect(tester, date).top),
        reason: 'the step is long: at the button the date is out of sight',
      );
      tester.takeAnnouncements();

      await tester.tap(find.text('Prosegui'));
      await tester.pumpAndSettle();

      expect(find.text('Informazioni generali'), findsOneWidget,
          reason: 'still on step 3');
      expect(find.text(_dateRequired), findsOneWidget);
      final page = _pageRect(tester, date);
      final field = tester.getRect(date);
      expect(field.top, greaterThanOrEqualTo(page.top));
      expect(field.bottom, lessThanOrEqualTo(page.bottom));
      final message = tester.getRect(find.text(_dateRequired));
      expect(message.bottom, lessThanOrEqualTo(page.bottom),
          reason: 'its message too');
      expect(_hasFocus(tester, date), isTrue);
      expect(tester.takeAnnouncements(),
          contains(isAccessibilityAnnouncement(_dateRequired)));
    });

    testWidgets('the message clears as soon as a date is typed',
        (tester) async {
      await _canaryToGeneralStep(tester);
      await _next(tester);
      expect(find.text(_dateRequired), findsOneWidget);

      await tester.enterText(fieldNamed('Data di nascita'), '01012023');
      await tester.pumpAndSettle();
      expect(find.text(_dateRequired), findsNothing);
    });
  });

  testWidgets(
      'choosing the size does not make the birth date complain; leaving it does',
      (tester) async {
    await _openWizard(tester);
    await tester.tap(find.text('Cane'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meticcio'));
    await tester.pumpAndSettle();
    await _next(tester);
    await _nameStep(tester, 'Thor');

    await _tapVisible(tester, find.descendant(
          of: find.widgetWithText(AppField, 'Taglia'),
          matching: find.byType(DropdownButtonFormField<String>),
        ));
    await tester.tap(find.textContaining('Media').last);
    await tester.pumpAndSettle();
    await tester.enterText(fieldNamed('Peso (facoltativo, kg)'), '23');
    await tester.pumpAndSettle();
    expect(find.text(_dateRequired), findsNothing);

    // Into the date and out of it, empty: now it says so.
    await _tapVisible(tester, fieldNamed('Data di nascita'));
    await _tapVisible(tester, fieldNamed('Peso (facoltativo, kg)'));
    expect(find.text(_dateRequired), findsOneWidget);
  });

  testWidgets(
      'each identity colour answers on 48 px, has its name and says which is chosen',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await _openWizard(tester);
    await tester.tap(find.text('Cane'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meticcio'));
    await tester.pumpAndSettle();
    await _next(tester);

    const names = [
      'Verde',
      'Ambra',
      'Blu',
      'Terracotta',
      'Verde acqua',
      'Viola',
      'Corallo',
      'Verde oliva',
    ];
    for (final name in names) {
      final dot = find.bySemanticsLabel(name);
      expect(dot, findsOneWidget, reason: name);
      final target =
          find.ancestor(of: dot, matching: find.byType(MinTapTarget)).first;
      final size = tester.getSize(target);
      expect(size.width, greaterThanOrEqualTo(48), reason: name);
      expect(size.height, greaterThanOrEqualTo(48), reason: name);
    }

    bool selected(String name) =>
        isSemantics(isSelected: true, isButton: true).matches(
            tester.getSemantics(find.bySemanticsLabel(name)),
            <dynamic, dynamic>{});
    final chosen = names.where(selected).toList();
    expect(chosen, hasLength(1));

    // A tap just outside the drawn dot chooses it.
    final other = chosen.single == 'Blu' ? 'Viola' : 'Blu';
    final dotRect = tester.getRect(find.bySemanticsLabel(other));
    await tester.ensureVisible(find.bySemanticsLabel(other));
    await tester.pumpAndSettle();
    final rect = tester.getRect(find.bySemanticsLabel(other));
    expect(rect.size, dotRect.size);
    await tester.tapAt(Offset(rect.center.dx, rect.bottom + 6));
    await tester.pumpAndSettle();
    expect(selected(other), isTrue);
    expect(selected(chosen.single), isFalse);
    semantics.dispose();
  });
}
