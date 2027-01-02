import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../design_system/avatar/avatar_models.dart';
import '../../../../design_system/avatar/avatar_spec.dart';
import '../../../../design_system/avatar/avatar_widgets.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pill_row.dart';
import '../../../../shared/widgets/unsaved_guard.dart';
import '../../data/pet_avatar_store.dart';
import '../../domain/pet_avatar_rules.dart';
import '../../domain/pet_models.dart';
import '../widgets/pet_avatar_controls.dart';
import '../widgets/pet_avatar_labels.dart';
import '../widgets/pet_avatar_stage.dart';
import '../widgets/pets_scaffold.dart';

/// Draws the avatar of [pet]. Nothing is kept until «Salva»; the photo and the profile
/// are never touched. Only for an animal that has a drawing ([avatarKindOf]).
class PetAvatarEditorPage extends StatefulWidget {
  const PetAvatarEditorPage({super.key, required this.pet, this.random});

  final PetProfile pet;

  /// For the tests.
  final math.Random? random;

  @override
  State<PetAvatarEditorPage> createState() => _PetAvatarEditorPageState();
}

class _PetAvatarEditorPageState extends State<PetAvatarEditorPage> {
  late final _random = widget.random ?? math.Random();
  late final PetAvatar? _saved = _savedAvatar();
  late final AvatarSpec _start = _saved?.spec ?? startingAvatarOf(widget.pet)!;
  late AvatarSpec _spec = _start;

  final _past = <AvatarSpec>[], _future = <AvatarSpec>[];
  static const _steps = 100;

  /// The avatar before the slider being moved: the whole movement is one step.
  AvatarSpec? _beforeSlide;
  AvatarTab _tab = AvatarTab.body;
  bool _saving = false;

  PetAvatar? _savedAvatar() {
    final saved = PetAvatarStore.instance.of(widget.pet.id);
    return saved != null && avatarFits(saved.spec, widget.pet.species, widget.pet.breed)
        ? saved
        : null;
  }

  void _remember(AvatarSpec before) {
    if (before == _spec) return;
    _past.add(before);
    if (_past.length > _steps) _past.removeAt(0);
    _future.clear();
  }

  void _change(AvatarSpec next) {
    final before = _beforeSlide ?? _spec;
    _beforeSlide = null;
    setState(() {
      _spec = next;
      _remember(before);
    });
  }

  void _slide(AvatarSpec next) {
    _beforeSlide ??= _spec;
    setState(() => _spec = next);
  }

  void _travel(List<AvatarSpec> from, List<AvatarSpec> to) => setState(() {
        _beforeSlide = null;
        to.add(_spec);
        _spec = from.removeLast();
      });

  Future<void> _save() async {
    setState(() => _saving = true);
    final done = await PetAvatarStore.instance.save(
      widget.pet.id,
      PetAvatar(_spec, shown: _saved?.shown ?? true),
    );
    if (!mounted) return;
    if (done) return Navigator.of(context).pop();
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.petAvatarNotSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final kind = avatarKindOf(widget.pet.species, widget.pet.breed)!;
    return UnsavedGuard(
      isDirty: () => _spec != _start,
      child: PetsScaffold(
        title: t.petAvatarOf(widget.pet.name),
        onBack: () => Navigator.of(context).maybePop(),
        body: LayoutBuilder(
          builder: (context, page) {
            // On a low page, or with large text, the animal scrolls with the rest.
            final fixed =
                page.maxHeight >= 520 && MediaQuery.textScalerOf(context).scale(16) <= 21;
            final head = _head(page.maxHeight);
            return Column(
              children: [
                if (fixed) ...head,
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    children: [
                      if (!fixed) ...head,
                      AvatarModelsRow(
                        models: [
                          for (final model in avatarModels[kind.species]!)
                            if (kind.body == null || model.body == kind.body) model,
                        ],
                        selected: _spec,
                        onChosen: _change,
                      ),
                      AvatarControls(
                        spec: _spec,
                        tab: _tab,
                        onChanged: _change,
                        onSliding: _slide,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(t.commonSave),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _head(double pageHeight) {
    final t = context.l10n;
    return [
      PetAvatarStage(
        spec: _spec,
        name: widget.pet.name,
        temperament: avatarTemperamentOf(widget.pet),
        height: (pageHeight * .36).clamp(180, 320),
      ),
      Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: AvatarPortraitDisc(_spec, size: 48),
          ),
          const Spacer(),
          OutlineIconButton(
            icon: Icons.undo_rounded,
            tooltip: t.petAvatarUndo,
            onPressed: _past.isEmpty ? null : () => _travel(_past, _future),
          ),
          OutlineIconButton(
            icon: Icons.redo_rounded,
            tooltip: t.petAvatarRedo,
            onPressed: _future.isEmpty ? null : () => _travel(_future, _past),
          ),
          OutlineIconButton(
            icon: Icons.casino_outlined,
            tooltip: t.petAvatarRandom,
            onPressed: () => _change(randomAvatar(
              _spec.species,
              _random,
              body: avatarKindOf(widget.pet.species, widget.pet.breed)!.body,
            )),
          ),
        ],
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: PillRow(
          children: [
            for (final tab in AvatarTab.values)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  key: ValueKey('avatar-tab-${tab.name}'),
                  label: Text(t.avatarTab(tab.name)),
                  selected: tab == _tab,
                  onSelected: (_) => setState(() => _tab = tab),
                ),
              ),
          ],
        ),
      ),
    ];
  }
}
