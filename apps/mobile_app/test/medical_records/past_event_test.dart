import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/medical_records/data/medical_records_repository.dart';
import 'package:vet_app_mobile/features/medical_records/domain/record_category.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pages/medical_record_upload_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// Owner, 30 Dec: past visits, courses and vaccines go in the record from the Storico.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<MedicalRecordEntry? Function()> open(WidgetTester tester, RecordCategory category) async {
    tester.view.physicalSize = const Size(411, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    MedicalRecordEntry? saved;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => saved = await Navigator.of(context).push(
            MaterialPageRoute<MedicalRecordEntry>(
              builder: (_) => MedicalRecordUploadPage(
                petName: 'Moka',
                initialCategory: category,
                initialDate: DateTime(2023, 4, 5),
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    // The notice on the documents, the first time.
    if (find.byType(AlertDialog).evaluate().isNotEmpty) {
      await tester.tap(find
          .descendant(of: find.byType(AlertDialog), matching: find.bySubtype<ButtonStyleButton>())
          .last);
      await tester.pumpAndSettle();
    }
    return () => saved;
  }

  Finder field(String label) => find
      .ancestor(of: find.text(label), matching: find.byType(Column))
      .first;
  Finder input(String label) =>
      find.descendant(of: field(label), matching: find.byType(EditableText)).first;

  testWidgets('a finished therapy keeps its first and last day', (tester) async {
    final saved = await open(tester, RecordCategory.therapy);
    const end = 'Ultimo giorno, se è finita (facoltativo)';
    await tester.enterText(input('Titolo'), 'Antibiotico');
    await tester.enterText(input('Note'), 'Con il pasto');
    await tester.enterText(input(end), '01/04/2023');
    await tester.pump();
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    expect(find.text('È prima dell’inizio'), findsOneWidget);
    expect(saved(), isNull);

    await tester.enterText(input(end), '12/04/2023');
    await tester.pump();
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    expect(saved()?.eventDate, DateTime(2023, 4, 5));
    expect(saved()?.notes, 'Fino al 12 apr 2023\nCon il pasto');
  });

  testWidgets('a visit has one day only', (tester) async {
    await open(tester, RecordCategory.visit);
    expect(find.text('Ultimo giorno, se è finita (facoltativo)'), findsNothing);
    expect(find.text('05/04/2023'), findsOneWidget);
  });
}
