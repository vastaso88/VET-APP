import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../data/pet_avatar_store.dart';
import '../../domain/pet_avatar_rules.dart';
import '../../domain/pet_models.dart';
import '../pages/pet_avatar_editor_page.dart';
import 'pet_avatar_stage.dart';
import 'pet_sections.dart';

/// The avatar in «Dati animale»: the animal that moves, whether it stands in for the
/// photo, and the way into the editor. Nothing for an animal that has no drawing, nor
/// for one in Ricordi, that keeps the face it had.
class PetAvatarCard extends StatelessWidget {
  const PetAvatarCard({super.key, required this.pet});

  final PetProfile pet;

  Future<void> _tell(BuildContext context, Future<bool> change) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = context.l10n.petAvatarNotSaved;
    if (!await change) messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _remove(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.petAvatarRemoveTitle(pet.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _tell(context, PetAvatarStore.instance.remove(pet.id));
  }

  @override
  Widget build(BuildContext context) {
    if (pet.isMemorial || pet.isAquarium || avatarKindOf(pet.species, pet.breed) == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: ListenableBuilder(
        listenable: PetAvatarStore.instance,
        builder: (context, _) {
          final t = context.l10n;
          final store = PetAvatarStore.instance;
          final saved = store.of(pet.id);
          final fits = saved != null && avatarFits(saved.spec, pet.species, pet.breed);
          final avatar = fits ? saved : null;
          return PetSection(
            title: t.petAvatarTitle,
            children: [
              if (avatar != null) ...[
                PetAvatarStage(
                  spec: avatar.spec,
                  name: pet.name,
                  temperament: avatarTemperamentOf(pet),
                  height: 240,
                ),
                const SizedBox(height: AppSpacing.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    t.petAvatarShow,
                    style: AppTextStyles.body.copyWith(color: AppColors.text),
                  ),
                  subtitle: Text(t.petAvatarShowHint, style: AppTextStyles.caption),
                  value: avatar.shown,
                  onChanged: (shown) => _tell(
                    context,
                    store.save(pet.id, PetAvatar(avatar.spec, shown: shown)),
                  ),
                ),
              ] else
                Text(
                  saved != null || store.isUnreadable(pet.id)
                      ? t.petAvatarOther
                      : t.petAvatarIntro(pet.name),
                  style: AppTextStyles.bodySmall,
                ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(builder: (_) => PetAvatarEditorPage(pet: pet)),
                    ),
                    icon: const Icon(Icons.brush_outlined, size: 18),
                    label: Text(avatar == null ? t.petAvatarCreate : t.petAvatarEdit),
                  ),
                  if (avatar != null)
                    TextButton.icon(
                      onPressed: () => _remove(context),
                      icon: Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                      label:
                          Text(t.petAvatarRemove, style: TextStyle(color: AppColors.danger)),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
