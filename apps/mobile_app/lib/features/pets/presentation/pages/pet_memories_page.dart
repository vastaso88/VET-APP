import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../data/pet_demo_store.dart';
import '../../domain/pet_models.dart';
import '../../domain/pet_value_labels.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/pets_scaffold.dart';
import 'pet_memorial_page.dart';
import 'memorial_choose_page.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/app_card.dart';

/// Pets moved to Ricordi (docs/product/17_ricordi_animali.md §6). A row
/// opens the pet's memorial page; deleting forever happens only there, with
/// a confirmation — never from a quick tap on this list.
class PetMemoriesPage extends StatefulWidget {
  const PetMemoriesPage({super.key});

  @override
  State<PetMemoriesPage> createState() => _PetMemoriesPageState();
}

class _PetMemoriesPageState extends State<PetMemoriesPage> {
  List<PetProfile> _pets = PetDemoStore.instance.memorialPets();

  @override
  void initState() {
    super.initState();
    PetDemoStore.changes.addListener(_reload);
  }

  @override
  void dispose() {
    PetDemoStore.changes.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    setState(() => _pets = PetDemoStore.instance.memorialPets());
  }

  Future<void> _open(PetProfile pet) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PetMemorialPage(pet: pet)),
    );
    if (!mounted) return;
    // The last memory brought back or deleted: nothing left to show here.
    if (PetDemoStore.instance.memorialPets().isEmpty) {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _choosePet() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const MemorialChoosePage(),
    ));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final canMove = PetDemoStore.instance.list().isNotEmpty;
    final moveLabel = context.l10n.petsEditMemorialAction;
    return PetsScaffold(
      title: context.l10n.petsMemoriesTitle,
      subtitle: context.l10n.petsMemoriesSubtitle,
      onBack: () => Navigator.of(context).maybePop(),
      body: _pets.isEmpty
          ? CenteredPageState(
              child: EmptyState.icon(
                icon: Icons.auto_awesome_outlined,
                text: context.l10n.petsMemoriesEmpty,
                padding: EmptyState.insidePage,
                action: canMove ? OutlinedButton(onPressed: _choosePet, child: Text(moveLabel)) : null,
              ),
            )
          : ListView.separated(
              itemCount: _pets.length + (canMove ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                if (index == _pets.length) {
                  return AppCard(
                    key: const ValueKey('memories-move-pet'),
                    canvasStyle: CanvasCardStyle.row,
                    onTap: _choosePet,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Row(children: [
                      Container(
                        width: 44, height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: AppColors.secondarySoft,
                          borderRadius: BorderRadius.circular(AppRadii.medium)),
                        child: Icon(Icons.favorite_border_rounded, color: AppColors.secondaryStrong),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Text(moveLabel, style: AppTextStyles.body.copyWith(
                        color: AppColors.text, fontWeight: FontWeight.w700))),
                      Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
                    ]),
                  );
                }
                final pet = _pets[index];
                return _MemoryRow(pet: pet, onTap: () => _open(pet));
              },
            ),
    );
  }
}

class _MemoryRow extends StatelessWidget {
  const _MemoryRow({required this.pet, required this.onTap});

  final PetProfile pet;
  final VoidCallback onTap;

  String _dateRange(BuildContext context) {
    final birth = localizedBirthDateLabel(pet.birthDateLabel);
    final memorialDate = pet.memorialDate;
    if (memorialDate == null) return birth;
    final formatted = formatAppDate(memorialDate, 'd MMM y');
    return birth.isEmpty
        ? context.l10n.petsMemoriesWithUsUntil(formatted)
        : context.l10n.petsMemoriesWithUsRange(birth, formatted);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      canvasStyle: CanvasCardStyle.paper,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pet.name,
                      style: AppTextStyles.title.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pet.speciesDisplayLabel} · ${pet.breedLabel}',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _dateRange(context),
                      style: AppTextStyles.caption.copyWith(color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              PetRingAvatar(pet: pet, size: 72, showRing: false),
              Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
            ],
          ),
    );
  }
}
