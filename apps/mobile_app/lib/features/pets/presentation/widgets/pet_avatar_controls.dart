import 'package:flutter/material.dart';

import '../../../../design_system/avatar/avatar_spec.dart';
import '../../../../design_system/avatar/avatar_widgets.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../design_system/tokens/avatar_inks.dart';
import '../../../../l10n/l10n.dart';
import 'pet_avatar_labels.dart';

enum AvatarTab { body, face, coat, marks }

/// The coat colours offered, with their name in the catalogue of the texts.
const _swatches = {
  'ink': 'ink',
  'paper': 'paper',
  '#29282b': 'black',
  '#767c82': 'ash',
  '#b5ada4': 'taupe',
  '#593b31': 'cocoa',
  '#926149': 'chestnut',
  '#c56e37': 'tawny',
  '#dba569': 'honey',
  '#f3d9b2': 'cream',
};

/// The choices of one [tab]. Every choice changes the whole recipe at once
/// ([onChanged]); a slider says also what it passes through ([onSliding]).
class AvatarControls extends StatefulWidget {
  const AvatarControls({
    super.key,
    required this.spec,
    required this.tab,
    required this.onChanged,
    required this.onSliding,
  });

  final AvatarSpec spec;
  final AvatarTab tab;
  final ValueChanged<AvatarSpec> onChanged;
  final ValueChanged<AvatarSpec> onSliding;

  @override
  State<AvatarControls> createState() => _AvatarControlsState();
}

class _AvatarControlsState extends State<AvatarControls> {
  AvatarSide _side = AvatarSide.right;
  String? _markKey;

  AvatarSpec get _spec => widget.spec;

  /// A choice that also changed the length of the coat says so.
  void _choose(AvatarSpec next) {
    final before = _spec;
    widget.onChanged(next);
    final t = context.l10n;
    final String note;
    if (next.longFur && !before.longFur && (next.head != before.head || next.bib != before.bib)) {
      note = t.petAvatarLongFurNote;
    } else if (!next.longFur &&
        before.longFur &&
        (next.head != before.head || next.bib != before.bib)) {
      note = t.petAvatarShortFurNote;
    } else {
      return;
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(note)));
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: switch (widget.tab) {
          AvatarTab.body => _body(),
          AvatarTab.face => _face(),
          AvatarTab.coat => _coat(),
          AvatarTab.marks => _marks(),
        },
      );

  List<Widget> _body() {
    final t = context.l10n;
    final species = _spec.species;
    return [
      // The build of a rodent is the animal it is: the profile says it.
      if (species != AvatarSpecies.rodent)
        _Group(
          t.petAvatarBuildLabel,
          _drawn(species.bodies, _spec.body, _spec.withBody, t.avatarBody, whole: true),
        ),
      _Group(
        t.petAvatarFurLabel,
        _words(
          const ['short', 'long'],
          _spec.longFur ? 'long' : 'short',
          (fur) => _choose(_spec.withFur(long: fur == 'long')),
        ),
      ),
      _Group(
        t.petAvatarProportionsLabel,
        Column(
          children: [
            _proportion('height', _spec.height, (n) => _spec.copyWith(height: n)),
            _proportion('width', _spec.width, (n) => _spec.copyWith(width: n)),
            _proportion('head', _spec.headSize, (n) => _spec.copyWith(headSize: n)),
          ],
        ),
      ),
      if (!species.isSmall)
        _Group(
          t.petAvatarTailLabel,
          _drawn(
            species.tails,
            _spec.tail,
            (tail) => _spec.copyWith(tail: tail),
            t.avatarTail,
            whole: true,
          ),
        ),
    ];
  }

  List<Widget> _face() {
    final t = context.l10n;
    final species = _spec.species;
    final ear = _spec.ears[_side]!;
    return [
      _Group(t.petAvatarHeadLabel, _drawn(species.heads, _spec.head, _spec.withHead, t.avatarHead)),
      _Group(t.petAvatarSideLabel, hint: t.petAvatarSideHint, _sides(_side, (side) {
        setState(() => _side = side);
      })),
      _Group(
        t.petAvatarEarLabel,
        _drawn(
          species.ears,
          ear.shape,
          (shape) => _spec.withEar(_side, ear.copyWith(shape: shape)),
          t.avatarEar,
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          t.petAvatarNotch,
          style: AppTextStyles.body.copyWith(color: AppColors.text),
        ),
        value: ear.notch,
        onChanged: (notch) => widget.onChanged(_spec.withEar(_side, ear.copyWith(notch: notch))),
      ),
      if (ear.tone case final tone?)
        _Group(
          t.petAvatarEarColor,
          _palette(tone, (tone) => _spec.withEar(_side, ear.copyWith(tone: tone))),
        ),
      _Group(
        t.petAvatarIrisLabel,
        Wrap(children: [
          for (final iris in AvatarSpec.irises)
            _Swatch(
              color: AvatarInks.iris(iris),
              name: t.avatarColor(iris),
              selected: iris == _spec.eyes[_side],
              onTap: () => widget.onChanged(_spec.withEye(_side, iris)),
            ),
        ]),
      ),
      OutlinedButton.icon(
        onPressed: () => widget.onChanged(_spec.withSideOnBoth(_side)),
        icon: const Icon(Icons.flip_rounded, size: 18),
        label: Text(t.petAvatarBothSides),
      ),
    ];
  }

  List<Widget> _coat() {
    final t = context.l10n;
    return [
      _Group(t.petAvatarBaseColor, _palette(_spec.base, _spec.withBase)),
      _Group(
        t.petAvatarMarkColor,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChoiceChip(
              label: Text(t.avatarColor('auto')),
              selected: _spec.accent == 'auto',
              onSelected: (_) => widget.onChanged(_spec.copyWith(accent: 'auto')),
            ),
            _palette(_spec.accent, (tone) => _spec.copyWith(accent: tone)),
          ],
        ),
      ),
      _Group(
        t.petAvatarChestLabel,
        _words(AvatarSpec.bibs, _spec.bib, (bib) => _choose(_spec.withBib(bib))),
      ),
      _Group(
        t.petAvatarBlazeLabel,
        _words(
          AvatarSpec.blazes,
          _spec.blaze,
          (blaze) => widget.onChanged(_spec.copyWith(blaze: blaze)),
        ),
      ),
      // A guinea pig has no tail to be seen.
      if (_spec.tail != 'absent') ...[
        _Group(
          t.petAvatarTailColor,
          _palette(_spec.tailTone, (tone) => _spec.copyWith(tailTone: tone)),
        ),
        _Group(
          t.petAvatarTipLabel,
          _words(
            const ['solid', 'contrast'],
            _spec.contrastTip ? 'contrast' : 'solid',
            (tip) => widget.onChanged(_spec.copyWith(contrastTip: tip == 'contrast')),
          ),
        ),
      ],
    ];
  }

  List<Widget> _marks() {
    final t = context.l10n;
    final mark = _spec.markOf(_markKey ?? '') ?? _spec.marks.firstOrNull;
    String nameOf(AvatarMark mark) =>
        t.petAvatarMarkOnSide(t.avatarMark(mark.shape), t.avatarSide(mark.side.name));
    Widget slider(String part, int value, int min, int max, AvatarMark Function(int n) moved) =>
        _AvatarSlider(
          label: t.avatarMarkPlace(part),
          value: value,
          min: min,
          max: max,
          onSliding: (n) => widget.onSliding(_spec.withMark(mark!.key, moved(n))),
          onChanged: (n) => widget.onChanged(_spec.withMark(mark!.key, moved(n))),
        );
    const reach = AvatarMark.reach;
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text(
          '${t.petAvatarMarksHint} ${t.petAvatarSideHint}',
          style: AppTextStyles.bodySmall,
        ),
      ),
      Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final shape in AvatarMark.shapes)
            for (final side in AvatarSide.values)
              if (AvatarMark(shape, side) case final place)
                FilterChip(
                  key: ValueKey('avatar-mark-${place.key}'),
                  label: Text(nameOf(place)),
                  // On the animal; the one in the hand has a stronger edge.
                  selected: _spec.markOf(place.key) != null,
                  side: mark?.key == place.key
                      ? BorderSide(color: AppColors.primary, width: 2)
                      : null,
                  onSelected: (_) {
                    setState(() => _markKey = place.key);
                    if (_spec.markOf(place.key) == null) {
                      widget.onChanged(_spec.withMark(place.key, place));
                    }
                  },
                ),
        ],
      ),
      if (mark != null)
        _Group(
          nameOf(mark),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              slider('x', mark.x, -reach, reach, (n) => mark.copyWith(x: n)),
              slider('y', mark.y, -reach, reach, (n) => mark.copyWith(y: n)),
              slider('scale', mark.scale, AvatarMark.minScale, AvatarMark.maxScale,
                  (n) => mark.copyWith(scale: n)),
              TextButton.icon(
                onPressed: () => widget.onChanged(_spec.withMark(mark.key, null)),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(t.petAvatarMarkRemove),
              ),
            ],
          ),
        ),
    ];
  }

  // --- the pieces ---------------------------------------------------------------

  /// Each choice as this very animal would be with it.
  Widget _drawn(
    List<String> keys,
    String selected,
    AvatarSpec Function(String key) withKey,
    String Function(String key) name, {
    bool whole = false,
  }) =>
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final key in keys)
            if (withKey(key) case final next)
              _DrawnChoice(
                spec: next,
                whole: whole,
                name: name(key),
                selected: key == selected,
                onTap: () => _choose(next),
              ),
        ],
      );

  Widget _words(List<String> keys, String selected, ValueChanged<String> onChosen) => Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final key in keys)
            ChoiceChip(
              label: Text(context.l10n.avatarDetail(key)),
              selected: key == selected,
              onSelected: (_) => onChosen(key),
            ),
        ],
      );

  Widget _sides(AvatarSide selected, ValueChanged<AvatarSide> onChosen) => Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final side in AvatarSide.values)
            ChoiceChip(
              label: Text(context.l10n.avatarSide(side.name)),
              selected: side == selected,
              onSelected: (_) => onChosen(side),
            ),
        ],
      );

  Widget _palette(String selected, AvatarSpec Function(String tone) withTone) => Wrap(
        children: [
          for (final MapEntry(key: tone, value: name) in _swatches.entries)
            _Swatch(
              color: AvatarInks.coat(tone),
              name: context.l10n.avatarColor(name),
              selected: tone == selected.toLowerCase(),
              onTap: () => widget.onChanged(withTone(tone)),
            ),
        ],
      );

  Widget _proportion(String part, int value, AvatarSpec Function(int n) withValue) =>
      _AvatarSlider(
        label: context.l10n.avatarProportion(part),
        value: value,
        min: AvatarSpec.minProportion,
        max: AvatarSpec.maxProportion,
        onSliding: (n) => widget.onSliding(withValue(n)),
        onChanged: (n) => widget.onChanged(withValue(n)),
      );
}

/// Finished animals to start from.
class AvatarModelsRow extends StatelessWidget {
  const AvatarModelsRow({
    super.key,
    required this.models,
    required this.selected,
    required this.onChosen,
  });

  final List<AvatarSpec> models;
  final AvatarSpec selected;
  final ValueChanged<AvatarSpec> onChosen;

  @override
  Widget build(BuildContext context) => _Group(
        context.l10n.petAvatarModels,
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (i, model) in models.indexed)
              _DrawnChoice(
                spec: model,
                whole: true,
                name: context.l10n.petAvatarModel(i + 1),
                selected: model == selected,
                onTap: () => onChosen(model),
              ),
          ],
        ),
      );
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.child, {this.hint});

  final String title;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: AppTextStyles.caption.copyWith(color: AppColors.text)),
            ),
            if (hint case final hint?) Text(hint, style: AppTextStyles.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      );
}

class _DrawnChoice extends StatelessWidget {
  const _DrawnChoice({
    required this.spec,
    required this.whole,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final AvatarSpec spec;
  final bool whole;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  static const _side = 72.0;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.medium);
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          width: MediaQuery.textScalerOf(context).scale(92),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.borderStrong,
                    width: selected ? 3 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.medium - 4),
                  child: ColoredBox(
                    color: avatarGroundOf(spec),
                    child: AvatarStill(spec, size: _side, whole: whole),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                name,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  color: selected ? AppColors.text : AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: name,
        excludeSemantics: true,
        onTap: onTap,
        child: Tooltip(
          message: name,
          child: InkResponse(
            onTap: onTap,
            radius: 24,
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: Container(
                  width: 40,
                  height: 40,
                  padding: EdgeInsets.all(selected ? 3 : 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: selected ? Border.all(color: AppColors.primary, width: 3) : null,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderStrong),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _AvatarSlider extends StatelessWidget {
  const _AvatarSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onSliding,
    required this.onChanged,
  });

  final String label;
  final int value, min, max;
  final ValueChanged<int> onSliding, onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                Expanded(child: Text(label, style: AppTextStyles.bodySmall)),
                Text('$value', style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            semanticFormatterCallback: (n) => '$label ${n.round()}',
            onChanged: (n) => onSliding(n.round()),
            onChangeEnd: (n) => onChanged(n.round()),
          ),
        ],
      );
}
