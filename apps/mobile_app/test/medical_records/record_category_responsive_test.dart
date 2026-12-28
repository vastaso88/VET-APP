import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/medical_records/data/medical_records_repository.dart';
import 'package:vet_app_mobile/features/medical_records/domain/record_category.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pages/record_category_page.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

const _title = 'Analisi di laboratorio con nome documento particolarmente esteso';
class _Records extends MedicalRecordsRepository {
  @override
  Future<List<MedicalRecordEntry>> loadRecords() async => [
    for (final (id, petId, title) in [
      ('a', 'qa-pet', _title),
      ('b', 'other-pet', 'Non mostrare questo documento'),
      ('c', 'qa-pet', 'Solo titolo.pdf'),
    ]) MedicalRecordEntry(
      id: id, petId: petId, petName: 'Milo', title: title,
      subtitle: id == 'a' ? 'PDF · 12 KB' : '', meta: '', badge: '', detailSource: '', createdAt: '',
      timeline: const [], category: RecordCategory.document,
      createdOn: DateTime(2026, 12, 12),
    ),
  ];
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('long record and suggestion stay readable at 320px 2x dark=$dark',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      AppColors.use(dark ? AppPalette.dark : AppPalette.light);
      addTearDown(() {
        AppColors.use(AppPalette.light);
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      const pet = PetProfile(id: 'qa-pet', name: 'Milo', species: 'Gatto',
        breed: '', birthDateLabel: '', sex: 'Sconosciuto', weightLabel: '',
        medicalNote: '', healthBadge: '', nextVisitLabel: '', avatarEmoji: 'M',
        accentColor: Colors.teal, identityColor: AppIdentityColors.amber);
      await tester.pumpWidget(MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('it'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: RecordCategoryPage(pet: pet, category: RecordCategory.document,
          repository: _Records()),
      ));
      await tester.pumpAndSettle();
      final title = find.text(_title);
      expect(title, findsOneWidget);
      expect(tester.widget<Text>(title).maxLines, isNull);
      expect(find.text('Non mostrare questo documento'), findsNothing);
      final meta = find.byKey(const ValueKey('record-category-meta-a'));
      expect(tester.widget<Text>(meta).data, endsWith(' · PDF'));
      final unknown = find.byKey(const ValueKey('record-category-meta-c'));
      // The second row is lazily built below the first long 2x record.
      await tester.scrollUntilVisible(unknown, 120,
        scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(unknown);
      await tester.pumpAndSettle();
      expect(unknown.hitTestable(), findsOneWidget);
      expect(tester.widget<Text>(unknown).data, isNot(contains('PDF')));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
