import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/reminder_form.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/formatters/date_input_formatter.dart';
import 'package:vet_app_mobile/shared/widgets/pill_row.dart';
import 'package:vet_app_mobile/shared/widgets/typed_date_field.dart';

/// Two pets may have the same name: each one's Promemoria tab, and the
/// calendar filtered on it, show only its own reminders (matched by id,
/// not by name). The name is used only for a reminder that has no id.

PetProfile _pet(String id, Color color) => PetProfile(
      id: id,
      name: 'Luna',
      species: 'Cane',
      breed: 'Meticcio',
      birthDateLabel: '',
      sex: 'Femmina',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: 'L',
      accentColor: Colors.white,
      identityColor: color,
    );

final _petA = _pet('same-name-a', Colors.brown);
final _petB = _pet('same-name-b', Colors.teal);

const _ofA = 'Vaccino della prima Luna';
const _ofB = 'Vaccino della seconda Luna';
const _withoutId = 'Promemoria senza id';
const _titles = [_ofA, _ofB, _withoutId];

ReminderEntry _entry(String id, String title, String? petId) => ReminderEntry(
      id: id,
      petName: 'Luna',
      petId: petId,
      title: title,
      kind: EventKind.spot,
      dueAt: DateTime.now().add(const Duration(days: 5)),
    );

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Set<String> _shown() =>
    {for (final title in _titles) if (find.text(title).evaluate().isNotEmpty) title};

void main() {
  setUpAll(() => initializeDateFormatting('it'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a reminder with an id belongs only to the pet with that id', () {
    expect(reminderIsOfPet(_entry('x', _ofA, _petA.id), _petA), isTrue);
    expect(reminderIsOfPet(_entry('x', _ofA, _petA.id), _petB), isFalse);
    // No id: the name stands in.
    expect(reminderIsOfPet(_entry('x', _withoutId, null), _petA), isTrue);
    expect(reminderIsOfPet(_entry('x', _withoutId, null), _petB), isTrue);
  });

  testWidgets('each pet tab and each pet filter shows only that pet\'s reminders',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 1600);
    addTearDown(tester.view.reset);

    final repository = RemindersRepository();
    for (final reminder in [
      _entry('same-name-1', _ofA, _petA.id),
      _entry('same-name-2', _ofB, _petB.id),
      _entry('same-name-3', _withoutId, null),
    ]) {
      await tester.runAsync(() => repository.saveReminder(reminder));
    }

    Future<Set<String>> inTab(PetProfile pet) async {
      await tester.pumpWidget(_app(PetDetailPage(pet: pet)));
      await _settle(tester);
      final shown = _shown();
      await tester.pumpWidget(const SizedBox());
      return shown;
    }

    expect(await inTab(_petA), {_ofA, _withoutId});
    expect(await inTab(_petB), {_ofB, _withoutId});

    // The calendar's pet filter: two chips both called «Luna».
    await tester.runAsync(() => PetDemoStore.instance.upsert(_petA));
    await tester.runAsync(() => PetDemoStore.instance.upsert(_petB));
    addTearDown(() async {
      await PetDemoStore.instance.delete(_petA.id);
      await PetDemoStore.instance.delete(_petB.id);
    });

    await tester.pumpWidget(_app(RemindersCalendarPage(initialDay: _entry('', '', null).dueAt)));
    await _settle(tester);
    expect(_shown(), _titles.toSet());

    final chips = find.descendant(of: find.byType(PillRow), matching: find.text('Luna'));
    expect(chips, findsNWidgets(2));
    final byChip = <Set<String>>[];
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(chips.at(i));
      await tester.tap(chips.at(i));
      await _settle(tester);
      byChip.add(_shown());
    }
    expect(byChip, unorderedEquals([
      {_ofA, _withoutId},
      {_ofB, _withoutId},
    ]));
    await tester.pumpWidget(const SizedBox());
  });

  group('the form keeps the pet\'s id', () {
    late List<ReminderEntry> saved;

    Future<void> pumpForm(WidgetTester tester, ReminderForm form) async {
      saved = [];
      await tester.binding.setSurfaceSize(const Size(420, 2200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_app(Scaffold(body: SingleChildScrollView(child: form))));
      await tester.pump();
    }

    Future<void> fillAndSave(WidgetTester tester) async {
      await tester.enterText(find.byType(TextFormField).first, 'Vaccino');
      final now = DateTime.now();
      await tester.enterText(
        find.descendant(of: find.byType(TypedDateField), matching: find.byType(TextFormField)),
        formatDateForInput(DateTime(now.year, now.month, now.day + 3)),
      );
      final button = find.widgetWithText(FilledButton, 'Salva');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
    }

    testWidgets('a new reminder is saved on the pet it was created for', (tester) async {
      await pumpForm(
        tester,
        ReminderForm(
          petName: 'Luna',
          petId: _petB.id,
          initial: null,
          onSave: (r) => saved.add(r),
          onCancel: () {},
        ),
      );
      await fillAndSave(tester);
      expect(saved.single.petId, _petB.id);
    });

    testWidgets('an edited reminder stays on its own pet', (tester) async {
      await pumpForm(
        tester,
        ReminderForm(
          petName: 'Luna',
          initial: _entry('same-name-edit', _ofB, _petB.id),
          onSave: (r) => saved.add(r),
          onCancel: () {},
        ),
      );
      await fillAndSave(tester);
      expect(saved.single.petId, _petB.id);
    });
  });
}
