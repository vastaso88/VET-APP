import 'package:flutter/material.dart';

import '../../../../../design_system/tokens/app_colors.dart';
import '../../../../../design_system/tokens/app_radii.dart';
import '../../../../../design_system/tokens/app_spacing.dart';
import '../../../../../design_system/tokens/app_text_styles.dart';
import '../../../../../l10n/l10n.dart';
import '../../../../shared/widgets/min_tap_target.dart';
import '../../../../shared/widgets/pill_row.dart';
import '../../../pets/domain/pet_models.dart';
import '../../domain/reminder_calendar.dart';
import 'reminder_page_parts.dart';

/// With one animal there is nothing to choose between.
bool showsPetFilter(List<PetProfile> pets) => pets.length > 1;

/// The animal of [pets] with [id]; null for «Tutti», and when that animal is no
/// longer there (deleted, moved to Ricordi).
PetProfile? filteredPet(List<PetProfile> pets, String? id) {
  if (id == null || !showsPetFilter(pets)) return null;
  for (final pet in pets) {
    if (pet.id == id) return pet;
  }
  return null;
}

/// «Tutti» and one pill per animal: the filter of the reminders list, of its
/// calendar and of Home's.
class PetFilterBar extends StatelessWidget {
  const PetFilterBar(
      {super.key, required this.pets, required this.selected, required this.onSelect});

  final List<PetProfile> pets;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return PillRow(
      children: [
        ReminderKindChip(
            label: context.l10n.remindersFilterAll,
            selected: selected == null,
            onTap: () => onSelect(null)),
        for (final pet in pets) ...[
          const SizedBox(width: AppSpacing.sm),
          _PetChip(
              pet: pet,
              selected: selected == pet.id,
              onTap: () => onSelect(pet.id)),
        ],
      ],
    );
  }
}

class _PetChip extends StatelessWidget {
  const _PetChip(
      {required this.pet, required this.selected, required this.onTap});

  final PetProfile pet;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MinTapTarget(
      onTap: onTap,
      child: Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
                color: selected ? AppColors.primary : AppColors.borderStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PetInitialMark(pet: pet),
              const SizedBox(width: 6),
              Text(
                pet.name,
                style: AppTextStyles.caption.copyWith(
                  color: selected ? AppColors.onPrimary : AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
