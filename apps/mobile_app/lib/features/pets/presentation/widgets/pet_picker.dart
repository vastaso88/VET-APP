import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../domain/pet_format.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/pet_models.dart';
import '../../domain/pet_value_labels.dart';
import 'pet_avatar.dart';

/// Breed (or species of a small animal) when the owner gave one, else the kind
/// of animal. The scientific name in brackets stays out of a line this short.
String petShortLine(PetProfile pet) {
  final breed = pet.breed.split(' (').first.trim();
  if (pet.isAquarium || breed.isEmpty || breed == 'Altro') {
    return pet.speciesDisplayLabel;
  }
  // In the app language, like the list and the card (collaudo giro 27, phone).
  return localizedBreedLabel(pet.breed.trim()).split(' (').first.trim();
}

/// Asks "which animal?", each with its face; null when the owner goes back.
Future<PetProfile?> showPetPicker(BuildContext context, List<PetProfile> pets) {
  return showDialog<PetProfile>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text(dialogContext.l10n.remindersChoosePet),
      children: [
        for (final pet in pets)
          SimpleDialogOption(
            key: ValueKey('pick-pet-${pet.id}'),
            onPressed: () => Navigator.of(dialogContext).pop(pet),
            child: Row(
              children: [
                PetRingAvatar(pet: pet, size: 36),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.title.copyWith(fontSize: 15),
                      ),
                      // Two animals may have the same name.
                      Text(
                        petShortLine(pet),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}


/// Home chat's own full-screen chooser. The shared modal picker still serves
/// reminders and other actions. The selected profile (not its name) is returned
/// to the existing chat consent and limit flow; dismissing returns null.
Future<PetProfile?> showChatPetPicker(
  BuildContext context, List<PetProfile> pets, {DateTime? now}
) => Navigator.of(context).push<PetProfile>(MaterialPageRoute(
  builder: (_) => ChatPetPickerPage(pets: pets, now: now),
));

class ChatPetPickerPage extends StatelessWidget {
  const ChatPetPickerPage({required this.pets, this.now, super.key});

  final List<PetProfile> pets;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: t.homeAskQuokka, showBack: true),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.md),
          children: [
            Text(t.remindersChoosePet, style: AppTextStyles.bodySmall),
            const SizedBox(height: AppSpacing.md),
            for (final pet in pets) ...[
              Semantics(
                button: true,
                child: InkWell(
                  key: ValueKey('pick-pet-${pet.id}'),
                  onTap: () => Navigator.of(context).pop(pet),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 72),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Row(children: [
                      PetRingAvatar(pet: pet, size: 48, showRing: false),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(pet.name, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                        Text([
                          petShortLine(pet),
                          if (petAgeLabel(pet.birthDateLabel, now: now, l10n: t) case final age?) age,
                        ].join(' · '), style: AppTextStyles.bodySmall),
                      ])),
                      Icon(Icons.chevron_right_rounded, color: AppColors.secondaryStrong),
                    ]),
                  ),
                ),
              ),
              Divider(height: 1, color: AppColors.border),
            ],
          ],
        ),
      ),
    );
  }
}
