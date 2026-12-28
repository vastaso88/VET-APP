import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../monitoring/domain/body_condition.dart';
import '../../../monitoring/domain/body_condition_guide.dart';
import '../../../monitoring/presentation/widgets/body_condition_picker.dart';
import '../../../settings/data/unit_settings_store.dart';
import '../../../settings/domain/unit_conversion.dart';
import '../../../settings/domain/unit_system.dart';
import '../../data/pet_demo_store.dart';
import '../../../billing/data/plan_access_refusal.dart';
import '../pet_create_refused_message.dart';
import '../../domain/fish_species.dart';
import '../../domain/pet_breeds.dart';
import '../../domain/pet_details.dart';
import '../../domain/pet_species_breeds.dart';
import '../../domain/pet_identity_colors.dart';
import '../../domain/pet_format.dart';
import '../../domain/pet_models.dart';
import '../../domain/pet_value_labels.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/regional_defaults.dart';
import '../../../../shared/formatters/date_input_formatter.dart';
import '../../../../shared/widgets/typed_date_field.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../../shared/widgets/min_tap_target.dart';
import 'pet_avatar.dart';
import '../pages/pet_portrait_page.dart';
import 'pet_form_fields.dart';
import 'pet_sections.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_card.dart';

class PetProfileDraft {
  const PetProfileDraft({
    required this.name,
    required this.species,
    required this.breed,
    this.birthDate,
    required this.sex,
    this.weightKg,
    required this.medicalNote,
    required this.identityColor,
    this.photoBytes,
    this.photoTouched = false,
    this.aquariumStock = const [],
    this.habitat,
    this.dogSizeCategory,
    this.isSterilized,
    this.microchipNumber,
    this.coatColor,
    this.bodyCondition,
    this.activityLevel,
  });

  final String name;
  final String species;
  final String? breed;

  /// Null for a multi-fish aquarium — there's no single "birth date" for a
  /// whole tank. Still asked for a single pet (including a lone fish).
  final DateTime? birthDate;
  final String sex;
  final double? weightKg;
  final String medicalNote;
  final Color identityColor;
  final Uint8List? photoBytes;

  /// True only when the owner picked or removed a photo in this form. A
  /// persisted photo the owner never touched must not be cleared on save.
  final bool photoTouched;
  final List<FishStock> aquariumStock;
  final HabitatDetails? habitat;
  final String? dogSizeCategory;

  /// Profile v2 details, all optional (null = not given or not applicable to
  /// the species): neutering, 15-digit microchip, coat colour, body condition
  /// and activity level codes.
  final bool? isSterilized;
  final String? microchipNumber;
  final String? coatColor;
  final String? bodyCondition;
  final String? activityLevel;
}

/// Species that live in an enclosure worth describing (dimensions, water/
/// substrate, equipment) rather than roaming free in the house.
bool _speciesHasHabitat(String? species) =>
    species == 'Pesce' || species == 'Rettili e anfibi' || species == 'Uccello';

/// Number of steps of the creation flow.
const _kWizardSteps = 4;

class PetProfileForm extends StatefulWidget {
  const PetProfileForm({
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    super.key,
    this.initialPet,
    this.footerActions,
    this.stepped = false,
    this.onFinish,
  });

  final PetProfile? initialPet;
  final String title;
  final String submitLabel;
  final Future<void> Function(PetProfileDraft draft) onSubmit;

  /// Rendered below the save button — used for pet-lifecycle actions
  /// (delete, move to Ricordi) that only make sense when editing an
  /// existing pet, never while creating one.
  final Widget? footerActions;

  /// Step-by-step creation (4 steps and a "Profilo creato!" screen) instead of
  /// the single page. [onSubmit] must then only save: the form itself shows the
  /// final screen, and [onFinish] runs when the owner taps "Fine".
  final bool stepped;
  final VoidCallback? onFinish;

  @override
  State<PetProfileForm> createState() => _PetProfileFormState();
}

class _PetProfileFormState extends State<PetProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;
  late final TextEditingController _microchipController;
  late final TextEditingController _coatColorController;
  late String? _species;
  late String? _breed;
  bool _otherBreed = false;
  final _otherBreedController = TextEditingController();
  late String? _dogSizeCategory;
  late String? _sex;
  late bool? _sterilized;
  late String? _bodyCondition;
  late String? _activityLevel;
  late final TextEditingController _birthDateController;
  Uint8List? _photoBytes;
  bool _photoTouched = false;
  bool _submitting = false;
  late Color _identityColor;
  late bool _isAquarium;
  late List<FishStock> _aquariumStock;
  late final TextEditingController _lengthController;
  late final TextEditingController _widthController;
  late final TextEditingController _heightController;
  late final TextEditingController _volumeController;
  late final TextEditingController _temperatureController;
  late final TextEditingController _substrateController;
  late final TextEditingController _habitatNotesController;

  /// True once the owner has typed into the Litri field themselves — after
  /// that, changing a dimension no longer overwrites their value.
  bool _volumeManuallyEdited = false;
  bool _isAutoUpdatingVolume = false;

  /// True after a "Prosegui"/save that found errors: from then on the form
  /// re-checks itself as the owner edits, until every error is gone. Before
  /// that each field speaks only for itself (choosing the size must not make
  /// the birth date complain).
  bool _showErrors = false;
  final _birthDateFieldKey = GlobalKey<FormFieldState<String>>();
  bool _pickingBirthDate = false;

  // Step-by-step creation only.
  int _step = 0;
  bool _done = false;
  String _createdName = '';
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final pet = widget.initialPet;
    final habitat = pet?.habitat;
    _nameController = TextEditingController(text: pet?.name ?? '');
    _notesController = TextEditingController(text: pet?.medicalNote ?? '');
    _microchipController = TextEditingController(text: pet?.microchipNumber ?? '');
    _coatColorController = TextEditingController(text: pet?.coatColor ?? '');
    _species = pet?.species;
    _breed = _normalizeBreed(pet?.breed);
    final initialBreed = _breed;
    if (initialBreed == 'Altro') {
      _otherBreed = true;
    } else if (initialBreed != null && _species != null && !(_species == 'Pesce' && (pet?.isAquarium ?? false)) &&
        isCustomBreed(initialBreed, PetDemoStore.breedsForSpecies(_species!))) {
      _otherBreed = true;
      _otherBreedController.text = initialBreed;
    }
    // After the species: small animals are weighed in grams.
    _weightController = TextEditingController(text: _weightFromLabel(pet?.weightLabel));
    _dogSizeCategory = pet?.dogSizeCategory;
    // A pet still carrying a combined value ("Femmina sterilizzata") is shown
    // as sex + neutering switch.
    final legacySex = splitLegacySex(pet?.sex);
    _sex = legacySex.sex == null || legacySex.sex!.isEmpty ? null : legacySex.sex;
    _sterilized = pet?.isSterilized ?? legacySex.sterilized;
    _bodyCondition = pet?.bodyCondition;
    _activityLevel = pet?.activityLevel;
    final initialBirthDate = _parseBirthDate(pet?.birthDateLabel);
    _birthDateController = TextEditingController(
      text: initialBirthDate == null ? '' : formatDateForInput(initialBirthDate),
    );
    _photoBytes = pet?.photoBytes;
    _identityColor = pet?.identityColor ?? PetDemoStore.instance.nextDefaultIdentityColor();
    _isAquarium = pet?.isAquarium ?? false;
    _aquariumStock = List.of(pet?.aquariumStock ?? const []);
    _lengthController = TextEditingController(text: _cmField(habitat?.lengthCm));
    _widthController = TextEditingController(text: _cmField(habitat?.widthCm));
    _heightController = TextEditingController(text: _cmField(habitat?.heightCm));
    _volumeController = TextEditingController(text: _litersField(habitat?.volumeLiters));
    _volumeController.addListener(() {
      if (_isAutoUpdatingVolume) return;
      _volumeManuallyEdited = true;
    });
    _temperatureController = TextEditingController(
      text: temperatureLabelIn(habitat?.temperatureLabel ?? '', _units),
    );
    _substrateController = TextEditingController(text: habitat?.substrate ?? '');
    _habitatNotesController = TextEditingController(text: habitat?.notes ?? '');
  }

  UnitSystem get _units => UnitSettingsStore.instance.system;

  /// Number as shown in a field in the owner's unit ("23,6"), one decimal.
  String _fieldNumber(double value) => formatDecimal(value);

  double? _typedNumber(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

  /// A dimension field (cm, or inches in the imperial/USA systems) as cm.
  int? _typedCm(TextEditingController controller) {
    final value = _typedNumber(controller.text);
    return value == null ? null : displayToCm(value, _units);
  }

  String _cmField(int? cm) => cm == null
      ? ''
      : (_units.usesInches ? _fieldNumber(cmToDisplay(cm, _units)) : cm.toString());

  /// The liters field (US gallons in the USA system) as liters.
  int? _typedLiters() {
    final value = _typedNumber(_volumeController.text);
    return value == null ? null : displayToLiters(value, _units);
  }

  String _litersField(int? liters) {
    if (liters == null) return '';
    return _units.usesUsGallons
        ? _fieldNumber(litersToDisplay(liters.toDouble(), _units))
        : liters.toString();
  }

  void _recalculateVolume() {
    if (_volumeManuallyEdited) return;
    final length = _typedCm(_lengthController);
    final width = _typedCm(_widthController);
    final height = _typedCm(_heightController);
    if (length == null || width == null || height == null) return;

    final liters = (length * width * height / 1000).round();
    _isAutoUpdatingVolume = true;
    _volumeController.text = _litersField(liters);
    _isAutoUpdatingVolume = false;
  }

  Future<void> _pickPhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    final bytes = result?.files.single.bytes;
    if (bytes == null || !mounted) return;
    setState(() {
      _photoBytes = bytes;
      _photoTouched = true;
    });
  }

  void _removePhoto() => setState(() {
        _photoBytes = null;
        _photoTouched = true;
      });

  Future<void> _openAddSpeciesSheet() async {
    final existing = _aquariumStock.map((stock) => foldBreedText(stock.species)).toSet();
    final options = [
      fishGenericLabel,
      ...aquariumFishSpecies,
      otherEntryLabel,
    ].where((name) => isOtherBreedEntry(name) || !existing.contains(foldBreedText(name))).toList();

    final selected = await _pickBreed(options);
    if (selected == null || !mounted) return;
    final species = isOtherBreedEntry(selected) ? await _askSpeciesName() : selected;
    if (species == null || species.trim().isEmpty || !mounted) return;
    if (existing.contains(foldBreedText(species))) return;
    setState(
      () => _aquariumStock = [
        ..._aquariumStock,
        FishStock(species: species.trim(), maleCount: 1),
      ],
    );
  }

  /// The "Altra specie (scrivi)" entry of the aquarium: asks for the name.
  Future<String?> _askSpeciesName() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.petsFormOtherSpeciesDialogTitle),
        content: AppField(
          label: dialogContext.l10n.petsFormBreedSpeciesLabel,
          child: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: dialogContext.l10n.petsFormOtherSpeciesHint),
            onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(dialogContext.l10n.commonAdd),
          ),
        ],
      ),
    );
  }

  void _changeMaleCount(int index, int count) {
    if (count < 0) return;
    setState(() {
      _aquariumStock = [
        for (var i = 0; i < _aquariumStock.length; i++)
          i == index ? _aquariumStock[i].copyWith(maleCount: count) : _aquariumStock[i],
      ];
    });
  }

  void _changeFemaleCount(int index, int count) {
    if (count < 0) return;
    setState(() {
      _aquariumStock = [
        for (var i = 0; i < _aquariumStock.length; i++)
          i == index ? _aquariumStock[i].copyWith(femaleCount: count) : _aquariumStock[i],
      ];
    });
  }

  void _removeStock(int index) {
    setState(() {
      _aquariumStock = [
        for (var i = 0; i < _aquariumStock.length; i++)
          if (i != index) _aquariumStock[i],
      ];
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _otherBreedController.dispose();
    _birthDateController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    _microchipController.dispose();
    _coatColorController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _volumeController.dispose();
    _temperatureController.dispose();
    _substrateController.dispose();
    _habitatNotesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _isAquariumProfile => _species == 'Pesce' && _isAquarium;

  bool get _weighsInGrams => !_units.usesPounds && isWeighedInGrams(_species, _breed);

  /// The species changed (dropdown or chip): breed, size and aquarium choices
  /// belonged to the previous one. Sex is kept: fish simply never use it.
  void _onSpeciesChanged(String? value) {
    setState(() {
      _species = value;
      _breed = null;
      _otherBreed = false;
      _otherBreedController.clear();
      _dogSizeCategory = null;
      // The assessment belongs to the previous species' guide.
      _bodyCondition = null;
      if (value != 'Pesce') {
        _isAquarium = false;
        _aquariumStock = [];
      }
    });
  }

  /// [items] in a column, [AppSpacing.md] apart; nulls (fields that don't
  /// apply to the species) are skipped.
  Widget _fields(List<Widget?> items) {
    final shown = items.whereType<Widget>().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < shown.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          shown[i],
        ],
      ],
    );
  }

  // ---- fields (shared by the single page and the steps) --------------------

  Future<void> _openPortrait() async {
    final species = _species;
    if (species == null) return;
    var choosePhoto = false;
    final color = await Navigator.of(context).push<Color>(
      MaterialPageRoute<Color>(
        builder: (_) => PetPortraitPage(
          species: species,
          breed: _breed,
          initialColor: _identityColor,
          onChoosePhoto: () => choosePhoto = true,
        ),
      ),
    );
    if (!mounted) return;
    if (color != null) setState(() => _identityColor = color);
    if (choosePhoto) await _pickPhoto();
  }

  Widget _photoField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PhotoPicker(
          species: _species ?? '',
          breed: _breed,
          photoBytes: _photoBytes,
          photoPath: _photoTouched ? null : widget.initialPet?.photoPath,
          identityColor: _identityColor,
          onPick: _pickPhoto,
          onPortrait: _species == null ? null : _openPortrait,
          onRemove: _photoBytes == null && (_photoTouched || widget.initialPet?.photoPath == null)
              ? null
              : _removePhoto,
        ),
        const SizedBox(height: AppSpacing.sm),
        FieldLabel(context.l10n.petsFormIdentityColor),
        _IdentityColorPicker(
          value: _identityColor,
          onChanged: (color) => setState(() => _identityColor = color),
        ),
      ],
    );
  }

  Widget _nameField() {
    return AppField(
      label: context.l10n.petsFormNameLabel,
      child: TextFormField(
        controller: _nameController,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          hintText: context.l10n.petsFormNameHint,
          helperText: widget.stepped ? ' ' : null,
        ),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        // "Prosegui" becomes the full button once there is a name.
        onChanged: (_) => setState(() {}),
        validator: (value) {
          if ((value ?? '').trim().isEmpty) {
            return context.l10n.petsFormNameError;
          }
          return null;
        },
      ),
    );
  }

  Widget _speciesDropdown() {
    return AppField(
      label: context.l10n.petsFormSpeciesLabel,
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: _species,
        decoration: InputDecoration(hintText: context.l10n.petsFormSpeciesHint),
        items: PetDemoStore.speciesOptions
            .map(
              (option) => DropdownMenuItem<String>(
                value: option.label,
                child: Text(localizedSpeciesLabel(option.label)),
              ),
            )
            .toList(growable: false),
        onChanged: _onSpeciesChanged,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return context.l10n.petsFormSpeciesError;
          }
          return null;
        },
      ),
    );
  }

  Widget _speciesChips() {
    return PetSpeciesChips(
      value: _species,
      onChanged: _onSpeciesChanged,
      validator: (value) =>
          value == null || value.trim().isEmpty ? context.l10n.petsFormSpeciesError : null,
    );
  }

  /// Right under the fish chip: one fish (picked by species) or a whole tank.
  Widget? _profileTypeField() {
    if (_species != 'Pesce') return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.petsFormProfileType, style: AppTextStyles.caption),
        const SizedBox(height: AppSpacing.xs),
        _FishKindChoice(
          aquarium: _isAquarium,
          onChanged: (value) => setState(() {
            _isAquarium = value;
            _breed = null;
            _otherBreed = false;
            _otherBreedController.clear();
          }),
        ),
      ],
    );
  }

  /// The aquarium's population editor, or the breed picker (and its "other"
  /// text field) for any single pet.
  Widget _breedOrStockField() {
    if (_isAquariumProfile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.petsFormAquariumPopulation, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.xs),
          _AquariumStockEditor(
            stock: _aquariumStock,
            onAdd: _openAddSpeciesSheet,
            onChangeMale: _changeMaleCount,
            onChangeFemale: _changeFemaleCount,
            onRemove: _removeStock,
          ),
        ],
      );
    }
    return _fields([_breedPicker(), if (_otherBreed) _otherBreedField()]);
  }

  /// Dogs and cats choose a "razza"; every other animal a "specie".
  bool get _usesBreedWord => speciesUsesBreedWord(_species);

  String? _breedError() {
    if (_species == null || _isAquariumProfile || _otherBreed) return null;
    final breed = _normalizeBreed(_breed);
    if (breed != null) return null;
    return _usesBreedWord
        ? context.l10n.petsFormBreedRequired
        : context.l10n.petsFormBreedSpeciesRequired;
  }

  Widget _breedPicker() {
    final breedOptions = _breedOptionsForSelectedSpecies();
    return FormField<String>(
      // A new field (and no stale error) whenever the species or the fish
      // profile type changes.
      key: ValueKey('breed-$_species-$_isAquarium'),
      initialValue: _breed,
      validator: (_) => _breedError(),
      builder: (field) => AppField(
        label: petBreedFieldLabel(context.l10n, _species),
        child: InkWell(
          onTap: _species == null
              ? null
              : () async {
                  final picked = await _pickBreed(breedOptions);
                  if (picked == null || !mounted) return;
                  setState(() {
                    if (isOtherBreedEntry(picked)) {
                      _otherBreed = true;
                      _breed = _otherBreedController.text.trim().isEmpty
                          ? 'Altro'
                          : _otherBreedController.text.trim();
                    } else {
                      _otherBreed = false;
                      _breed = picked == 'Razza non specificata' ? null : picked;
                    }
                  });
                  field.didChange(picked);
                },
          borderRadius: BorderRadius.circular(AppRadii.medium),
          child: InputDecorator(
            decoration: InputDecoration(
              errorText: field.errorText,
              // The place of the error is kept: nothing jumps when it comes.
              helperText: widget.stepped ? ' ' : null,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _breedDisplay(context.l10n),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: _breedIsPlaceholder ? AppColors.mutedText : AppColors.text,
                    ),
                  ),
                ),
                Icon(Icons.search_rounded, color: AppColors.secondaryStrong),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _otherBreedField() {
    return AppField(
      label: _usesBreedWord
          ? context.l10n.petsFormOtherBreedLabel
          : context.l10n.petsFormOtherSpeciesLabel,
      child: TextFormField(
        controller: _otherBreedController,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: _usesBreedWord
              ? context.l10n.petsFormOtherBreedHint
              : context.l10n.petsFormOtherSpeciesHint,
        ),
        validator: (value) => (value ?? '').trim().isEmpty
            ? (_usesBreedWord
                ? context.l10n.petsFormBreedTextRequired
                : context.l10n.petsFormBreedSpeciesTextRequired)
            : null,
        onChanged: (value) => setState(() {
          _breed = value.trim().isEmpty ? 'Altro' : value.trim();
        }),
      ),
    );
  }

  bool get _isMixedBreed => _breed == meticcioBreedLabel || _breed == catMeticcioBreedLabel;

  /// "Di razza" / "Meticcio" (dogs and cats): Meticcio needs no further input.
  Widget _pureOrMixedField() {
    return PetTwoWayToggle(
      firstLabel: context.l10n.petsWizardPureBred,
      secondLabel: context.l10n.petsWizardMixedBreed,
      secondSelected: _isMixedBreed,
      onChanged: (mixed) => setState(() {
        _otherBreed = false;
        _otherBreedController.clear();
        _breed = mixed
            ? (_species == 'Gatto' ? catMeticcioBreedLabel : meticcioBreedLabel)
            : null;
      }),
    );
  }

  Widget? _dogSizeField() {
    if (!speciesHasSize(_species)) return null;
    return PetCodeDropdown(
      label: context.l10n.petsFormDogSizeLabelShort,
      hint: context.l10n.petsFormDogSizeHint,
      value: _dogSizeCategory,
      codes: PetDemoStore.dogSizeCategories,
      labelOf: localizedDogSizeLabel,
      onChanged: (value) => setState(() => _dogSizeCategory = value),
    );
  }

  Widget? _habitatField() {
    if (!_speciesHasHabitat(_species)) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(petHabitatLabel(_species, context.l10n)),
        _HabitatFields(
          showVolume: _species == 'Pesce',
          lengthController: _lengthController,
          widthController: _widthController,
          heightController: _heightController,
          volumeController: _volumeController,
          temperatureController: _temperatureController,
          substrateController: _substrateController,
          notesController: _habitatNotesController,
          onDimensionChanged: _recalculateVolume,
        ),
      ],
    );
  }

  /// A multi-fish aquarium has no single "birth date" — asked only for a
  /// single pet (a lone fish included).
  Widget? _birthDateField() {
    if (_isAquariumProfile) return null;
    return AppField(
      label: context.l10n.petsFormBirthDateLabel,
      // Checked when the owner leaves it (not while the calendar is open),
      // then again as they correct it; never because another field changed.
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (hasFocus) {
          if (!hasFocus && !_pickingBirthDate) _birthDateFieldKey.currentState?.validate();
        },
        child: _birthDateInput(),
      ),
    );
  }

  Widget _birthDateInput() {
    return TypedDateField(
      fieldKey: _birthDateFieldKey,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      controller: _birthDateController,
      onPick: _pickBirthDate,
      pickIcon: Icon(Icons.calendar_month_rounded, color: AppColors.secondaryStrong),
      decoration: InputDecoration(hintText: appDateInputText(context.l10n.petsFormBirthDateHint)),
      validator: (value) {
        final raw = (value ?? '').trim();
        if (raw.isEmpty) {
          return context.l10n.petsFormBirthDateRequired;
        }
        final parsed = parseStrictDate(raw);
        if (parsed == null) {
          return appDateInputText(context.l10n.petsFormBirthDateInvalid);
        }
        if (parsed.isAfter(DateTime.now())) {
          return context.l10n.petsFormBirthDateFuture;
        }
        return null;
      },
    );
  }

  /// Fish don't get a standalone Sesso field: for an aquarium, one sex value
  /// for the whole tank doesn't make sense — it's tracked per species instead,
  /// right in the population editor. A single fish just doesn't show it.
  Widget? _sexField() {
    if (_species == 'Pesce') return null;
    return PetSexField(
      value: _sex,
      onChanged: (value) => setState(() => _sex = value),
    );
  }

  Widget? _sterilizedField() {
    if (!speciesHasNeutering(_species, breed: _breed)) return null;
    return PetSwitchTile(
      label: context.l10n.petsFormSterilized,
      value: _sterilized ?? false,
      onChanged: (value) => setState(() => _sterilized = value),
    );
  }

  Widget? _weightField() {
    if (!speciesHasWeight(_species)) return null;
    final grams = _weighsInGrams;
    return AppField(
      label: grams
            ? context.l10n.petsFormWeightLabelG
            : _units.usesPounds
                ? context.l10n.petsFormWeightLabelLb
                : context.l10n.petsFormWeightLabelKg,
      child: TextFormField(
        controller: _weightController,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        textInputAction: TextInputAction.next,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9,.\s]')),
        ],
        decoration: InputDecoration(hintText: grams
              ? context.l10n.petsFormWeightHintG
              : _units.usesPounds
                  ? context.l10n.petsFormWeightHintLb
                  : context.l10n.petsFormWeightHintKg),
        validator: (value) {
          if ((value ?? '').trim().isEmpty) {
            return null;
          }
          final parsed = _parseWeight(value);
          if (parsed == null) {
            return context.l10n.petsFormWeightInvalid;
          }
          if (parsed <= 0) {
            return context.l10n.petsFormWeightPositive;
          }
          return null;
        },
      ),
    );
  }

  /// The reference-backed guide of the chosen species, or null: no guide, no
  /// body condition (nothing to pick, nothing stored).
  BodyConditionGuideKind? get _bodyConditionGuide =>
      bodyConditionGuideForSpecies(_species, breed: _breed);

  Widget? _bodyConditionField() {
    final guide = _bodyConditionGuide;
    if (guide == null) return null;
    return BodyConditionPicker(
      kind: guide,
      petName: _nameController.text.trim(),
      value: BodyCondition.fromCode(_bodyCondition),
      onChanged: (value) => setState(() => _bodyCondition = value?.code),
    );
  }

  Widget? _activityField() {
    if (!speciesHasActivity(_species, breed: _breed)) return null;
    return PetCodeDropdown(
      label: context.l10n.petsFormActivityLabel,
      hint: context.l10n.petsFormActivityHint,
      value: _activityLevel,
      codes: petActivityLevels,
      labelOf: localizedActivityLevelLabel,
      onChanged: (value) => setState(() => _activityLevel = value),
    );
  }

  Widget? _coatColorField() {
    if (!speciesHasCoatColor(_species)) return null;
    final furred = speciesHasCoat(_species, breed: _breed);
    return AppField(
      label: furred ? context.l10n.petsFormCoatColorLabel : context.l10n.petsFormColorLabel,
      child: TextFormField(
        controller: _coatColorController,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: furred ? context.l10n.petsFormCoatColorHint : context.l10n.petsFormColorHint),
      ),
    );
  }

  Widget? _microchipField() {
    if (!speciesHasMicrochip(_species, breed: _breed)) return null;
    return AppField(
      label: context.l10n.petsFormMicrochipLabel,
      child: TextFormField(
        controller: _microchipController,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        textInputAction: TextInputAction.next,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9\s-]')),
          LengthLimitingTextInputFormatter(25),
        ],
        decoration: InputDecoration(hintText: context.l10n.petsFormMicrochipHint),
        validator: (value) =>
            isValidMicrochip(value) ? null : context.l10n.petsFormMicrochipInvalid,
      ),
    );
  }

  Widget _notesField() {
    return AppField(
      label: context.l10n.petsFormNotesLabel,
      child: TextFormField(
        controller: _notesController,
        maxLines: 4,
        decoration: InputDecoration(hintText: context.l10n.petsFormNotesHint),
      ),
    );
  }

  // ---- layouts --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (widget.stepped) return _buildStepped(context);

    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        // After a save with errors, re-validate as the owner edits, so a message
        // clears as soon as its value becomes valid.
        autovalidateMode: _formAutovalidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The profile identity fields lead the edit page. Keep all existing
            // species-dependent fields in the same form and never persist
            // draft changes until the explicit save.
            if (widget.initialPet == null) ...[
              Text(widget.title, style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.md),
            ],
            _fields([
              _speciesDropdown(),
              _profileTypeField(),
              _nameField(),
              _breedOrStockField(),
              _birthDateField(),
              _sexField(),
              _photoField(),
            ]),
            const SizedBox(height: AppSpacing.lg),
            PetSection(
              flat: true,
              title: context.l10n.petsWizardStep3Title,
              children: [
                _fields([
                  _dogSizeField(),
                  _habitatField(),
                  _sterilizedField(),
                  _weightField(),
                  _bodyConditionField(),
                  _activityField(),
                  _coatColorField(),
                  _microchipField(),
                  _notesField(),
                ]),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const ValueKey('pet-form-save'),
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? PetLoader.small(color: AppColors.onPrimary)
                    : const Icon(Icons.save_rounded),
                label: Text(_submitting ? context.l10n.petsFormSaving : widget.submitLabel),
              ),
            ),
            if (widget.footerActions != null) widget.footerActions!,
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildStepped(BuildContext context) {
    if (_done) return _buildDone(context);

    final t = context.l10n;
    final titles = [
      t.petsWizardStep1Title,
      t.petsWizardStep2Title,
      t.petsWizardStep3Title,
      t.petsWizardStep4Title,
    ];
    final subtitles = [
      t.petsWizardStep1Subtitle,
      t.petsWizardStep2Subtitle,
      t.petsWizardStep3Subtitle,
      t.petsWizardStep4Subtitle,
    ];
    final isLast = _step == _kWizardSteps - 1;

    return PopScope(
      // Back inside the flow goes to the previous step; only from the first
      // step does it leave the page. Everything typed is kept (the controllers
      // live in this State, not in the step widgets).
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goToStep(_step - 1);
      },
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Form(
          key: _formKey,
          autovalidateMode: _formAutovalidateMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PetStepDots(current: _step, total: _kWizardSteps),
              const SizedBox(height: AppSpacing.md),
              PetSection(
                flat: true,
                title: titles[_step],
                subtitle: subtitles[_step],
                children: [_stepFields(_step)],
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  // It always answers (and says what is missing): only full when ready.
                  onPressed: _submitting ? null : _next,
                  style: _stepComplete
                      ? null
                      : ElevatedButton.styleFrom(
                          backgroundColor: AppColors.surfaceElevated,
                          foregroundColor: AppColors.primary,
                          side: BorderSide(color: AppColors.borderStrong),
                        ),
                  child: _submitting
                      ? PetLoader.small(color: AppColors.onPrimary)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                isLast ? t.petsWizardConfirm : t.petsWizardNext,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            if (!isLast) ...[
                              const SizedBox(width: AppSpacing.xs),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ],
                        ),
                ),
              ),
              if (_step > 0)
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _submitting ? null : () => _goToStep(_step - 1),
                    child: Text(t.petsWizardBack),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  /// Species first: everything after it depends on what animal it is.
  Widget _stepFields(int step) {
    switch (step) {
      case 0:
        return _fields([
          _speciesChips(),
          _profileTypeField(),
          if (_isAquariumProfile)
            _breedOrStockField()
          else if (_usesBreedWord) ...[
            _pureOrMixedField(),
            if (!_isMixedBreed) _breedOrStockField(),
          ] else if (_species != null)
            _breedOrStockField(),
        ]);
      case 1:
        return _fields([
          _photoField(),
          _nameField(),
          _sexField(),
        ]);
      case 2:
        return _fields([
          _birthDateField(),
          _dogSizeField(),
          _activityField(),
          _bodyConditionField(),
          _weightField(),
          _coatColorField(),
          _habitatField(),
        ]);
      default:
        return _fields([
          _microchipField(),
          _notesField(),
          _sterilizedField(),
        ]);
    }
  }

  Widget _buildDone(BuildContext context) {
    final t = context.l10n;
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xl),
        child: Column(
          children: [
            Container(
              width: 84,
              height: 84,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_rounded, size: 48, color: AppColors.success),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(t.petsWizardDoneTitle, style: AppTextStyles.heading, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              t.petsWizardDoneMessage(_createdName),
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _startAnother,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(t.petsWizardAddAnother),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.onFinish,
                child: Text(t.petsWizardFinish),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToStep(int step) {
    if (step < 0 || step >= _kWizardSteps) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _step = step;
      _showErrors = false;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  /// Whether the visible step has everything it cannot do without.
  bool get _stepComplete => switch (_step) {
        0 => _species != null &&
            _breedError() == null &&
            !(_otherBreed && _otherBreedController.text.trim().isEmpty) &&
            !(_isAquariumProfile && _aquariumStock.isEmpty),
        1 => _nameController.text.trim().isNotEmpty,
        _ => true,
      };

  /// Validates the visible step, then moves on (or saves, on the last step).
  void _next() {
    if (!_validateAndReveal()) return;
    if (_step == 0 && _isAquariumProfile && _aquariumStock.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.petsFormAquariumNeedsSpecies)),
      );
      return;
    }
    if (_step < _kWizardSteps - 1) {
      _goToStep(_step + 1);
      return;
    }
    _submit();
  }

  AutovalidateMode get _formAutovalidateMode =>
      _showErrors ? AutovalidateMode.onUserInteractionIfError : AutovalidateMode.disabled;

  /// Validates what is on screen. With errors, the first one (the highest on
  /// the page) is scrolled into view and gets the focus, so "Prosegui" never
  /// seems to do nothing; the form itself reads that message to screen readers.
  bool _validateAndReveal() {
    final form = _formKey.currentState;
    if (form == null) return false;
    _showErrors = true;
    final invalid = form.validateGranularly();
    if (invalid.isEmpty) return true;
    final first = invalid.reduce((a, b) => _topOf(a) <= _topOf(b) ? a : b);
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealField(first));
    return false;
  }

  double _topOf(FormFieldState<Object?> field) {
    final box = field.context.findRenderObject();
    return box is RenderBox && box.attached ? box.localToGlobal(Offset.zero).dy : double.infinity;
  }

  Future<void> _revealField(FormFieldState<Object?> field) async {
    if (!mounted || !field.mounted) return;
    final fieldContext = field.context;
    if (!_fullyVisible(fieldContext)) {
      await Scrollable.ensureVisible(
        fieldContext,
        // Room above for the field's title.
        alignment: 0.15,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
    if (!mounted || !field.mounted) return;
    _focusTarget(field.context)?.requestFocus();
  }

  /// Whether the field (with its message) is entirely inside the scrolling page.
  bool _fullyVisible(BuildContext fieldContext) {
    final scrollable = Scrollable.maybeOf(fieldContext);
    final box = fieldContext.findRenderObject();
    final viewport = scrollable?.context.findRenderObject();
    if (box is! RenderBox || viewport is! RenderBox) return true;
    final fieldTop = box.localToGlobal(Offset.zero).dy;
    final viewportTop = viewport.localToGlobal(Offset.zero).dy;
    return fieldTop >= viewportTop &&
        fieldTop + box.size.height <= viewportTop + viewport.size.height;
  }

  /// The text input inside a field, if it has one (choices such as the
  /// species chips are only brought into view: their message is read out).
  FocusNode? _focusTarget(BuildContext fieldContext) {
    FocusNode? text;
    void visit(Element element) {
      if (text != null) return;
      final widget = element.widget;
      if (widget is EditableText) {
        text = widget.focusNode;
        return;
      }
      element.visitChildren(visit);
    }

    fieldContext.visitChildElements(visit);
    return text;
  }

  /// Back to an empty step 1 for another animal.
  void _startAnother() {
    for (final controller in [
      _nameController,
      _weightController,
      _notesController,
      _microchipController,
      _coatColorController,
      _otherBreedController,
      _birthDateController,
      _lengthController,
      _widthController,
      _heightController,
      _volumeController,
      _temperatureController,
      _substrateController,
      _habitatNotesController,
    ]) {
      controller.clear();
    }
    setState(() {
      _species = null;
      _breed = null;
      _otherBreed = false;
      _dogSizeCategory = null;
      _sex = null;
      _sterilized = null;
      _bodyCondition = null;
      _activityLevel = null;
      _photoBytes = null;
      _photoTouched = false;
      _isAquarium = false;
      _aquariumStock = [];
      _volumeManuallyEdited = false;
      _identityColor = PetDemoStore.instance.nextDefaultIdentityColor();
      _createdName = '';
      _done = false;
      _step = 0;
      _showErrors = false;
    });
  }

  /// True while the breed row shows a hint ("Seleziona una razza") rather than a value.
  bool get _breedIsPlaceholder {
    if (_species == null || _otherBreed) return false;
    final breed = _breed;
    return breed == null || breed.isEmpty;
  }

  String _breedDisplay(AppLocalizations t) {
    if (_species == null) return t.petsFormBreedSelectSpeciesFirst;
    if (_otherBreed) {
      return localizedBreedLabel(_usesBreedWord ? otherBreedLabel : otherEntryLabel);
    }
    final breed = _breed;
    if (breed != null && breed.isNotEmpty) return localizedBreedLabel(breed);
    return _usesBreedWord ? t.petsFormBreedPlaceholder : t.petsFormBreedSpeciesPlaceholder;
  }

  Future<String?> _pickBreed(List<String> options) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (_) => _BreedPickerSheet(options: options),
    );
  }

  Future<void> _pickBirthDate() async {
    final initialDate = parseStrictDate(_birthDateController.text) ?? DateTime(2021, 1, 1);
    _pickingBirthDate = true;
    final DateTime? picked;
    try {
      picked = await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
        // The dialog's own "write" mode has no gg/mm/aaaa slashes; typing
        // already happens in the field next to this icon, so the dialog only
        // needs to offer the calendar.
        initialEntryMode: DatePickerEntryMode.calendarOnly,
      );
    } finally {
      _pickingBirthDate = false;
    }
    final date = picked;
    if (date == null || !mounted) return;
    setState(() => _birthDateController.text = formatDateForInput(date));
  }

  void _submit() async {
    if (!_validateAndReveal()) return;

    if (_isAquariumProfile && _aquariumStock.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.petsFormAquariumNeedsSpecies)),
      );
      return;
    }

    final microchip = normalizeMicrochip(_microchipController.text);
    final coatColor = _coatColorController.text.trim();
    final draft = PetProfileDraft(
      name: _nameController.text.trim(),
      species: _species!.trim(),
      breed: _isAquariumProfile ? null : _normalizeBreed(_breed),
      birthDate: _isAquariumProfile ? null : parseStrictDate(_birthDateController.text.trim()),
      // Fish have no Sesso field (see [_sexField]); an unanswered one is "non so".
      sex: _species == 'Pesce' ? sexUnknown : (_sex ?? sexUnknown),
      weightKg: speciesHasWeight(_species) ? _parseWeight(_weightController.text) : null,
      medicalNote: _notesController.text.trim(),
      identityColor: _identityColor,
      photoBytes: _photoBytes,
      photoTouched: _photoTouched,
      aquariumStock: _isAquariumProfile ? _aquariumStock : const [],
      habitat: _buildHabitat(),
      dogSizeCategory: speciesHasSize(_species) ? _dogSizeCategory : null,
      // A switch left off during creation reads as "no"; when editing, an
      // untouched unknown stays unknown.
      isSterilized: speciesHasNeutering(_species, breed: _breed)
          ? (_sterilized ?? (widget.stepped ? false : null))
          : null,
      microchipNumber:
          speciesHasMicrochip(_species, breed: _breed) && microchip.isNotEmpty ? microchip : null,
      coatColor: speciesHasCoatColor(_species) && coatColor.isNotEmpty ? coatColor : null,
      bodyCondition: _bodyConditionGuide == null ? null : _bodyCondition,
      activityLevel: speciesHasActivity(_species, breed: _breed) ? _activityLevel : null,
    );

    setState(() => _submitting = true);
    try {
      await widget.onSubmit(draft);
      if (widget.stepped && mounted) {
        setState(() {
          _done = true;
          _createdName = draft.name;
        });
      }
    } on PetCreateRefused catch (refused) {
      // The plan said no: definitive, nothing was kept. No "Profile created".
      if (refused.refusal.kind != PlanRefusalKind.subscriptionRequired && mounted) {
        await showPetCreateRefused(context, refused.refusal);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  HabitatDetails? _buildHabitat() {
    if (!_speciesHasHabitat(_species)) return null;

    final habitat = HabitatDetails(
      lengthCm: _typedCm(_lengthController),
      widthCm: _typedCm(_widthController),
      heightCm: _typedCm(_heightController),
      volumeLiters: _species == 'Pesce' ? _typedLiters() : null,
      temperatureLabel: temperatureLabelFromInput(_temperatureController.text, _units),
      substrate: _substrateController.text.trim(),
      notes: _habitatNotesController.text.trim(),
    );
    return habitat.isEmpty ? null : habitat;
  }

  List<String> _breedOptionsForSelectedSpecies() {
    final species = _species;
    if (species == null || species.trim().isEmpty) {
      return const ['Razza non specificata'];
    }
    return PetDemoStore.breedsForSpecies(species);
  }

  String? _normalizeBreed(String? breed) {
    final text = breed?.trim() ?? '';
    if (text.isEmpty || text == 'Razza non specificata') {
      return null;
    }
    return text;
  }

  double? _parseWeight(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return null;
    }

    final typed = double.tryParse(raw.replaceAll(',', '.'));
    if (typed == null) return null;
    // Typed in grams for small animals, otherwise in the owner's unit (kg or
    // lb); stored in kg.
    return _weighsInGrams ? typed / 1000 : displayToKg(typed, _units);
  }

  /// The weight field's text: the stored kg label, in the owner's unit.
  String _weightFromLabel(String? label) {
    final kg = parseWeightLabelKg(label ?? '');
    if (kg == null) return '';
    if (_weighsInGrams) return formatDecimal(kg * 1000);
    // Three decimals so a saved label ("32 g", "10,21 kg") comes back to the same
    // label when the profile is saved untouched.
    return formatDecimal(kgToDisplay(kg, _units), digits: 3);
  }

  DateTime? _parseBirthDate(String? label) {
    if (label == null || label.trim().isEmpty) {
      return null;
    }

    final parts = label.split(' ');
    if (parts.length < 3) {
      return null;
    }

    final day = int.tryParse(parts[0]);
    final month = _monthNumber(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) {
      return null;
    }

    return DateTime(year, month, day);
  }

  int? _monthNumber(String label) {
    const months = {
      'gen': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'mag': 5,
      'giu': 6,
      'lug': 7,
      'ago': 8,
      'set': 9,
      'ott': 10,
      'nov': 11,
      'dic': 12,
    };

    // formato salvato: sempre italiano. Saved labels may still use the old
    // capitalised form ("05 Mag 2021").
    return months[label.toLowerCase()];
  }

}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.species,
    required this.breed,
    required this.photoBytes,
    required this.identityColor,
    required this.onPick,
    this.photoPath,
    this.onRemove,
    this.onPortrait,
  });

  final String species;
  final String? breed;
  final Uint8List? photoBytes;
  final String? photoPath;
  final Color identityColor;
  final VoidCallback onPick;
  final VoidCallback? onRemove;
  final VoidCallback? onPortrait;

  @override
  Widget build(BuildContext context) {
    // One identity block, instead of an unrelated full-width portrait button.
    // Keep distinct real commands for photo selection, illustration and removal.
    final compactStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
    final avatar = PetRingAvatar.draft(
      species: species,
      breed: breed,
      photoBytes: photoBytes,
      photoPath: photoPath,
      color: identityColor,
      size: 56,
    );
    final actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        OutlinedButton.icon(
          key: const ValueKey('pet-form-photo'),
          style: compactStyle,
          onPressed: onPick,
          icon: const Icon(Icons.add_a_photo_outlined, size: 16),
          label: Text(
            photoBytes == null && photoPath == null
                ? context.l10n.petsFormPhotoAdd
                : context.l10n.petsFormPhotoChange,
          ),
        ),
        if (onPortrait != null)
          OutlinedButton.icon(
            key: const ValueKey('pet-form-portrait'),
            style: compactStyle,
            icon: const Icon(Icons.pets, size: 16),
            label: Text(context.l10n.canvasPortraitTitle),
            onPressed: onPortrait,
          ),
        if (onRemove != null)
          TextButton.icon(
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline, size: 16),
            label: Text(context.l10n.petsFormPhotoRemove),
          ),
      ],
    );
    return LayoutBuilder(builder: (context, constraints) {
      // International labels may wrap naturally. At narrow/large-text sizes
      // give all commands the full form width and keep their original hit areas.
      if (constraints.maxWidth < 300 ||
          MediaQuery.textScalerOf(context).scale(14) > 18) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [avatar, const SizedBox(height: AppSpacing.sm), actions],
        );
      }
      return Row(
        children: [
          avatar,
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: actions),
        ],
      );
    });
  }
}

/// "Pesce" / "Acquario": two cards, each saying what it registers.
class _FishKindChoice extends StatelessWidget {
  const _FishKindChoice({required this.aquarium, required this.onChanged});

  final bool aquarium;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      children: [
        _FishKindCard(
          icon: Icons.set_meal_outlined,
          title: t.petsFormFishSingleTitle,
          body: t.petsFormFishSingleBody,
          selected: !aquarium,
          onTap: () => onChanged(false),
        ),
        const SizedBox(height: AppSpacing.sm),
        _FishKindCard(
          icon: Icons.water_outlined,
          title: t.petsHabitatAquarium,
          body: t.petsFormFishAquariumBody,
          selected: aquarium,
          onTap: () => onChanged(true),
        ),
      ],
    );
  }
}

class _FishKindCard extends StatelessWidget {
  const _FishKindCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $body',
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.secondarySoft.withValues(alpha: 0.5) : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.borderStrong,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(icon, color: selected ? AppColors.primary : AppColors.mutedText),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(body, style: AppTextStyles.caption),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_circle_rounded, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AquariumStockEditor extends StatelessWidget {
  const _AquariumStockEditor({
    required this.stock,
    required this.onAdd,
    required this.onChangeMale,
    required this.onChangeFemale,
    required this.onRemove,
  });

  final List<FishStock> stock;
  final VoidCallback onAdd;
  final void Function(int index, int count) onChangeMale;
  final void Function(int index, int count) onChangeFemale;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (stock.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(context.l10n.petsFormNoSpeciesYet, style: AppTextStyles.bodySmall),
          )
        else
          ...stock.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _StockRow(
                item: entry.value,
                onChangeMale: (count) => onChangeMale(entry.key, count),
                onChangeFemale: (count) => onChangeFemale(entry.key, count),
                onRemove: () => onRemove(entry.key),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(context.l10n.petsFormAddSpecies),
        ),
      ],
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({
    required this.item,
    required this.onChangeMale,
    required this.onChangeFemale,
    required this.onRemove,
  });

  final FishStock item;
  final ValueChanged<int> onChangeMale;
  final ValueChanged<int> onChangeFemale;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    // Stacked, not a single Row: on a narrow phone, cramming the species
    // name in with the counter controls left it no room (e.g. "Danio
    // zebra" → "Da…"). Name + remove share the top line (both fixed,
    // short); the male/female counters — the part users actually adjust —
    // get their own full-width line below.
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.species,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.text, fontWeight: FontWeight.w600),
                ),
              ),
              _CompactIconButton(
                onPressed: onRemove,
                icon: Icons.close_rounded,
                color: AppColors.mutedText,
                tooltip: context.l10n.commonRemove,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          LayoutBuilder(builder: (context, constraints) {
            final male = _SexCounter(
              icon: Icons.male_rounded,
              label: context.l10n.petsValueSexMale,
              color: AppColors.info,
              count: item.maleCount,
              onChanged: onChangeMale,
            );
            final female = _SexCounter(
              icon: Icons.female_rounded,
              label: context.l10n.petsValueSexFemale,
              color: AppColors.secondaryStrong,
              count: item.femaleCount,
              onChanged: onChangeFemale,
            );
            if (constraints.maxWidth < 300 || MediaQuery.textScalerOf(context).scale(14) > 20) {
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                male, const SizedBox(height: AppSpacing.xs), female,
              ]);
            }
            return Row(children: [
              Expanded(child: male),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: female),
            ]);
          }),
        ],
      ),
    );
  }
}

/// One ♂ or ♀ stepper — used side by side in [_StockRow] so a fish
/// species' male and female counts are edited on the same line.
class _SexCounter extends StatelessWidget {
  const _SexCounter({
    required this.icon,
    required this.label,
    required this.color,
    required this.count,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final Color color;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(icon, size: 18, color: color)),
        const SizedBox(width: 2),
        _CompactIconButton(
          onPressed: count > 0 ? () => onChanged(count - 1) : null,
          icon: Icons.remove_circle_outline,
          color: AppColors.secondaryStrong,
          tooltip: context.l10n.commonDecrease,
        ),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall
                    .copyWith(fontWeight: FontWeight.w700, color: AppColors.text),
              ),
            ),
          ),
        ),
        _CompactIconButton(
          onPressed: () => onChanged(count + 1),
          icon: Icons.add_circle_outline,
          color: AppColors.secondaryStrong,
          tooltip: context.l10n.commonIncrease,
        ),
      ],
      ),
    );
  }
}

/// Full-sized touch target for stock counters; narrow layouts stack instead
/// of shrinking the interactive area.
class _CompactIconButton extends StatelessWidget {
  const _CompactIconButton({
    required this.onPressed,
    required this.icon,
    required this.color,
    required this.tooltip,
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final Color color;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      color: color,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    );
  }
}

/// Dimensions, temperature, substrate and setup notes for an aquarium,
/// terrarium or aviary — every field is optional, since owners fill in
/// whatever they actually know about the enclosure.
class _HabitatFields extends StatelessWidget {
  const _HabitatFields({
    required this.showVolume,
    required this.lengthController,
    required this.widthController,
    required this.heightController,
    required this.volumeController,
    required this.temperatureController,
    required this.substrateController,
    required this.notesController,
    required this.onDimensionChanged,
  });

  final bool showVolume;
  final TextEditingController lengthController;
  final TextEditingController widthController;
  final TextEditingController heightController;
  final TextEditingController volumeController;
  final TextEditingController temperatureController;
  final TextEditingController substrateController;
  final TextEditingController notesController;
  final VoidCallback onDimensionChanged;

  @override
  Widget build(BuildContext context) {
    final system = UnitSettingsStore.instance.system;
    final dimensionFormatters = [
      system.usesInches
          ? FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))
          : FilteringTextInputFormatter.digitsOnly,
    ];
    final lengthUnit = lengthUnitName(system);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AppField(
                label: context.l10n.petsFormHabitatLength,
                child: TextFormField(
                  controller: lengthController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: dimensionFormatters,
                  decoration: InputDecoration(hintText: lengthUnit),
                  onChanged: (_) => onDimensionChanged(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppField(
                label: context.l10n.petsFormHabitatWidth,
                child: TextFormField(
                  controller: widthController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: dimensionFormatters,
                  decoration: InputDecoration(hintText: lengthUnit),
                  onChanged: (_) => onDimensionChanged(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppField(
                label: context.l10n.petsFormHabitatHeight,
                child: TextFormField(
                  controller: heightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: dimensionFormatters,
                  decoration: InputDecoration(hintText: lengthUnit),
                  onChanged: (_) => onDimensionChanged(),
                ),
              ),
            ),
          ],
        ),
        if (showVolume) ...[
          const SizedBox(height: AppSpacing.md),
          AppField(
            label: system.usesUsGallons
                  ? context.l10n.petsFormHabitatUsGallons
                  : context.l10n.petsFormHabitatLiters,
            child: TextFormField(
              controller: volumeController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                system.usesUsGallons
                    ? FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))
                    : FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(hintText: context.l10n.petsFormHabitatVolumeHint),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        AppField(
          label: context.l10n.petsFormHabitatTemperature,
          child: TextFormField(
            controller: temperatureController,
            decoration: InputDecoration(hintText: system.usesFahrenheit
                  ? context.l10n.petsFormHabitatTemperatureHintF
                  : context.l10n.petsFormHabitatTemperatureHintC),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppField(
          label: context.l10n.petsFormHabitatSubstrate,
          child: TextFormField(
            controller: substrateController,
            decoration: InputDecoration(hintText: context.l10n.petsFormHabitatSubstrateHint),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppField(
          label: context.l10n.petsFormHabitatEquipment,
          child: TextFormField(
            controller: notesController,
            maxLines: 3,
            decoration: InputDecoration(hintText: context.l10n.petsFormHabitatEquipmentHint),
          ),
        ),
      ],
    );
  }
}

class _IdentityColorPicker extends StatelessWidget {
  const _IdentityColorPicker({required this.value, required this.onChanged});

  final Color value;
  final ValueChanged<Color> onChanged;

  /// The spoken name of an identity colour.
  static String nameOf(Color color, AppLocalizations t) => petIdentityColorName(color, t);

  @override
  Widget build(BuildContext context) {
    // Each dot is drawn at 30 px but answers on 48 x 48, and says its name
    // and whether it is the chosen one.
    return Wrap(
      children: [
        for (final color in petIdentityColors)
          MinTapTarget(
            onTap: () => onChanged(color),
            child: Semantics(
              button: true,
              selected: color == value,
              label: nameOf(color, context.l10n),
              onTap: () => onChanged(color),
              excludeSemantics: true,
              child: InkWell(
                onTap: () => onChanged(color),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppIdentityColors.shown(color),
                    border: Border.all(
                      color: color == value ? AppColors.text : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: color == value
                      ? const Icon(Icons.check_rounded, color: AppColors.onMedia, size: 16)
                      : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Searchable list of breeds. Typing narrows it; "Meticcio / altra razza" is
/// always offered so an unlisted breed can still be described.
class _BreedPickerSheet extends StatefulWidget {
  const _BreedPickerSheet({required this.options});

  final List<String> options;

  @override
  State<_BreedPickerSheet> createState() => _BreedPickerSheetState();
}

class _BreedPickerSheetState extends State<_BreedPickerSheet> {
  String _query = '';

  /// Ordered by the name shown in the current language (stored values intact).
  late final List<String> _options = sortedBreedsForDisplay(widget.options);

  @override
  Widget build(BuildContext context) {
    final query = foldBreedText(_query);
    // The free-text entry is always the last row, whatever was typed, so an
    // unlisted breed can be entered even when the search finds nothing.
    final freeText = _options.where(isOtherBreedEntry).toList(growable: false);
    final matches = [
      ..._options.where(
        (breed) => !isOtherBreedEntry(breed) && (query.isEmpty || breedMatchesQuery(breed, _query)),
      ),
      ...freeText,
    ];
    // Dogs and cats are searched by breed name; the scientific name only
    // matters for the other animal categories.
    final dogOrCat = widget.options.contains(otherBreedLabel);

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
              child: TextField(
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: dogOrCat
                      ? context.l10n.petsFormBreedSearchHint
                      : context.l10n.petsFormBreedSearchHintScientific,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (_, index) {
                        final breed = matches[index];
                        final pinned = isPinnedBreedEntry(breed);
                        final lastPinned = pinned &&
                            (index + 1 >= matches.length || !isPinnedBreedEntry(matches[index + 1]));
                        final tile = ListTile(
                          tileColor: pinned ? AppColors.secondarySoft.withValues(alpha: 0.35) : null,
                          leading: pinned ? Icon(Icons.pets_outlined, color: AppColors.secondaryStrong) : null,
                          title: Text(
                            breed == 'Razza non specificata'
                                ? context.l10n.petsBreedUnspecified
                                : localizedBreedLabel(breed),
                            style: pinned ? const TextStyle(fontWeight: FontWeight.w600) : null,
                          ),
                          onTap: () => Navigator.of(context).pop(breed),
                        );
                        if (!lastPinned) return tile;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [tile, const Divider(height: 1)],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
