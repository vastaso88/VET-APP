import '../widgets/medical_record_consent_proposal.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';

import '../../data/pet_demo_store.dart';
import '../../../monitoring/data/weight_measurements_repository.dart';
import '../../../monitoring/domain/weight_measurement.dart';
import '../../data/pet_photo_repository.dart';
import '../../domain/pet_models.dart';
import '../widgets/pet_profile_form.dart';
import '../widgets/pets_scaffold.dart';

class PetCreatePage extends StatelessWidget {
  const PetCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PetsScaffold(
      title: context.l10n.petsCreateTitle,
      onBack: () => Navigator.of(context).maybePop(),
      body: const _CreateForm(),
    );
  }
}

/// The step-by-step creation flow. The form saves through [onSubmit] and shows
/// its own "Profilo creato!" screen; "Fine" closes the page with the last pet
/// created (several can be added in a row with "Aggiungi un altro animale").
class _CreateForm extends StatefulWidget {
  const _CreateForm();

  @override
  State<_CreateForm> createState() => _CreateFormState();
}

class _CreateFormState extends State<_CreateForm> {
  PetProfile? _lastSaved;

  /// «Fine» was tapped: a second tap would also close the page below.
  bool _finishing = false;

  @override
  Widget build(BuildContext context) {
    return PetProfileForm(
      stepped: true,
      title: context.l10n.petsCreateFormTitle,
      submitLabel: context.l10n.petsCreateSubmit,
      onFinish: () async {
        if (_finishing) return;
        _finishing = true;
        final saved = _lastSaved;
        // Once the animal exists: may the assistant read its medical record?
        if (saved != null) await proposeMedicalRecordConsent(context, saved);
        if (!context.mounted) return;
        Navigator.of(context).pop(saved);
      },
      onSubmit: (draft) async {
        final pet = await PetDemoStore.instance.create(
          name: draft.name,
          species: draft.species,
          breed: draft.breed,
          birthDate: draft.birthDate,
          sex: draft.sex,
          weightKg: draft.weightKg,
          medicalNote: draft.medicalNote,
          identityColor: draft.identityColor,
          photoBytes: draft.photoBytes,
          aquariumStock: draft.aquariumStock,
          habitat: draft.habitat,
          dogSizeCategory: draft.dogSizeCategory,
          isSterilized: draft.isSterilized,
          microchipNumber: draft.microchipNumber,
          coatColor: draft.coatColor,
          bodyCondition: draft.bodyCondition,
          activityLevel: draft.activityLevel,
        );
        final weightKg = draft.weightKg;
        if (weightKg != null && supportsWeightMonitoring(pet)) {
          // The weight given at creation is the first weighing of the pet.
          final weighings = WeightMeasurementsRepository();
          await weighings.add(
            weighings.create(petId: pet.id, measuredOn: DateTime.now(), weightKg: weightKg),
          );
        }
        final raw = draft.photoBytes;
        final photoPath = raw == null ? null : await saveProfilePhoto(petId: pet.id, raw: raw);
        final saved = photoPath == null
            ? pet
            : await PetDemoStore.instance.upsert(pet.copyWith(photoPath: photoPath));
        _lastSaved = saved;
        if (!context.mounted) return;
        if (PetDemoStore.instance.isUnsynced(saved.id)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.petsCreateUnsyncedSnack)),
          );
        }
      },
    );
  }
}
