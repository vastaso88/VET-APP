import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_radii.dart';
import '../../../design_system/tokens/app_spacing.dart';
import '../../../design_system/tokens/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/regional_defaults.dart';
import '../../../shared/auth/current_owner.dart';
import '../../../shared/widgets/app_field.dart';
import '../../settings/presentation/pages/location_picker_page.dart';
import '../data/address_geocoder.dart';
import '../data/location_preference_store.dart';
import '../data/location_repository.dart';
import '../domain/coordinates.dart';

/// Asks for the residence where the owner is (Impostazioni, Mercatino, Vicino a
/// me) and saves it: nobody is sent to another tab to come back by themselves.
/// The pages listening to [LocationPreferenceStore] refresh on their own.
///
/// [useIt]: also measures from it from now on, for the pages that asked for it
/// because they had no position at all.
Future<void> setHomeResidence(
  BuildContext context, {
  bool useIt = false,
  AddressGeocoder? geocoder,
}) async {
  final result = await showDialog<GeocodedAddress>(
    context: context,
    builder: (_) => HomeAddressDialog(geocoder: geocoder),
  );
  if (result == null) return;
  final preference = LocationPreferenceStore.instance.preference.copyWith(
    mode: useIt ? LocationMode.homeResidence : null,
    home: result.coordinates,
    homeLabel: result.displayLabel,
    homeCountryCode: result.countryCode,
    homeCity: result.city,
    homeSavedAt: DateTime.now().toUtc(),
  );
  unawaited(LocationPreferenceStore.instance.update(preference));
  unawaited(LocationRepository().saveRemote(resolveCurrentOwnerId(), preference));
}

class HomeAddressDialog extends StatefulWidget {
  const HomeAddressDialog({super.key, this.geocoder})
      : title = null,
        confirmLabel = null;

  /// Only an address to look at, not the residence: without the way to the map, which
  /// is offered beside it.
  const HomeAddressDialog.elsewhere({
    super.key,
    required String this.title,
    required String this.confirmLabel,
    this.geocoder,
  });

  /// Null for the residence.
  final String? title;
  final String? confirmLabel;

  /// Injectable for widget tests.
  final AddressGeocoder? geocoder;

  @override
  State<HomeAddressDialog> createState() => _HomeAddressDialogState();
}

class _HomeAddressDialogState extends State<HomeAddressDialog> {
  late final AddressGeocoder _geocoder = widget.geocoder ?? NominatimAddressGeocoder();
  final _formKey = GlobalKey<FormState>();
  final _streetController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController(text: appHomeCountryDefault());

  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _streetController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  String? _required(String? value, String message) =>
      (value == null || value.trim().isEmpty) ? message : null;

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    GeocodedAddress? result;
    var unavailable = false;
    try {
      result = await _geocoder.geocode(
        street: _streetController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        city: _cityController.text.trim(),
        country: _countryController.text.trim(),
      );
    } on GeocodingUnavailable {
      unavailable = true;
    }
    if (!mounted) return;

    if (result == null) {
      setState(() {
        _submitting = false;
        // A search that could not run says nothing about what was written.
        _error = unavailable
            ? context.l10n.settingsHomeAddressUnavailable
            : context.l10n.settingsHomeAddressNotFound;
      });
      return;
    }
    Navigator.of(context).pop(result);
  }

  Future<void> _pickOnMap() async {
    final current = LocationPreferenceStore.instance.preference;
    final result = await Navigator.of(context).push<GeocodedAddress>(
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initialPosition: current.home ??
              current.current ??
              Coordinates(
                latitude: appRegionalFormat().mapLatitude,
                longitude: appRegionalFormat().mapLongitude,
              ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final format = appRegionalFormat();
    final postalCodeField = AppField(
      label: context.l10n.settingsHomeAddressPostalCode,
      child: TextFormField(
        controller: _postalCodeController,
        keyboardType: format.postalCodeNumeric ? TextInputType.number : TextInputType.text,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          hintText: context.l10n.commonExample(format.postalCodeExample),
        ),
      ),
    );
    final cityField = AppField(
      label: context.l10n.settingsHomeAddressCity,
      child: TextFormField(
        controller: _cityController,
        validator: (value) => _required(value, context.l10n.settingsHomeAddressCityRequired),
      ),
    );
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.large)),
      title: Text(widget.title ?? context.l10n.settingsLocationHomeTitle, style: AppTextStyles.title.copyWith(fontSize: 17)),
      content: Form(
        key: _formKey,
        // A red «Inserisci la città» goes away as soon as it is written.
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.title == null) ...[
                OutlinedButton.icon(
                  onPressed: _submitting ? null : _pickOnMap,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: Text(context.l10n.settingsLocationPickerTitle),
                  style: OutlinedButton.styleFrom(minimumSize: Size.zero),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(context.l10n.settingsHomeAddressOrType, style: AppTextStyles.bodySmall),
                const SizedBox(height: AppSpacing.sm),
              ],
              AppField(
                label: context.l10n.settingsHomeAddressStreet,
                child: TextFormField(controller: _streetController),
              ),
              const SizedBox(height: AppSpacing.md),
              // Germany/France/Spain/Italy/... write "10115 Berlin"; UK, US and
              // Australia write the city first and the code last.
              ...(format.postalCodeBeforeCity
                  ? [postalCodeField, const SizedBox(height: AppSpacing.md), cityField]
                  : [cityField, const SizedBox(height: AppSpacing.md), postalCodeField]),
              const SizedBox(height: AppSpacing.md),
              AppField(
                label: context.l10n.settingsHomeAddressCountry,
                child: TextFormField(
                  controller: _countryController,
                  validator: (value) =>
                      _required(value, context.l10n.settingsHomeAddressCountryRequired),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(_error!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.danger)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonCancel),
        ),
        TextButton(
          onPressed: _submitting ? null : _submit,
          child: Text(
            _submitting
                ? context.l10n.settingsHomeAddressSearching
                : widget.confirmLabel ?? context.l10n.commonSave,
          ),
        ),
      ],
    );
  }
}
