import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../l10n/regional_defaults.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../location/data/address_geocoder.dart';
import '../../../location/domain/coordinates.dart';
import '../../../location/presentation/center_pin_map_picker.dart';
import '../../../nearby_places/data/reverse_geocoder.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/app_field.dart';

/// Pick a point by panning the map under a fixed pin — same interaction as
/// "Segnala un luogo mancante" (report_missing_place_page.dart). Only one
/// reverse-geocoding request is made on confirmation of a panned point.
/// An optional explicit city search uses the existing authenticated geocoding
/// backend; no request is made while typing, and nothing is saved before confirmation.
class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({
    super.key,
    required this.initialPosition,
    this.reverseGeocoder,
    this.addressGeocoder,
  });

  final Coordinates initialPosition;

  /// Injectable for tests; defaults to Nominatim.
  final ReverseGeocoder? reverseGeocoder;
  final AddressGeocoder? addressGeocoder;

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  late Coordinates _position = widget.initialPosition;
  bool _confirming = false;
  bool _searching = false;
  int _mapRevision = 0;
  String? _error;
  GeocodedAddress? _matched;
  final _city = TextEditingController();
  final _country = TextEditingController(text: appHomeCountryDefault());

  @override
  void dispose() {
    _city.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _searchCity() async {
    if (_searching || _confirming) return;
    final city = _city.text.trim();
    final country = _country.text.trim();
    if (city.isEmpty || country.isEmpty) {
      setState(() => _error = city.isEmpty ? context.l10n.settingsHomeAddressCityRequired : context.l10n.settingsHomeAddressCountryRequired);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() { _searching = true; _error = null; _matched = null; });
    GeocodedAddress? result;
    try {
      result = await (widget.addressGeocoder ?? NominatimAddressGeocoder()).geocode(
        street: '', postalCode: '', city: city, country: country,
      );
    } catch (_) { /* Keep the same recoverable no-result state. */ }
    if (!mounted) return;
    final found = result;
    setState(() {
      _searching = false;
      if (found == null) {
        _error = context.l10n.settingsHomeAddressNotFound;
      } else {
        _matched = found;
        _position = found.coordinates;
        _mapRevision++;
      }
    });
  }

  void _onCenterChanged(Coordinates center) {
    _position = center;
    final match = _matched;
    if (match != null && ((match.coordinates.latitude - center.latitude).abs() > 0.00001 ||
        (match.coordinates.longitude - center.longitude).abs() > 0.00001)) {
      setState(() => _matched = null);
    }
  }

  Future<void> _confirm() async {
    if (_confirming || _searching) return;
    final match = _matched;
    if (match != null) {
      // The user explicitly confirms this exact provider match; retain its true
      // city/country metadata without a redundant reverse request.
      Navigator.of(context).pop(match);
      return;
    }
    setState(() => _confirming = true);
    final point = _position;
    String? label;
    try {
      label = await (widget.reverseGeocoder ?? ReverseGeocoder()).addressOf(point);
    } catch (_) { /* Coordinates remain an honest fallback. */ }
    if (!mounted) return;
    setState(() => _confirming = false);
    Navigator.of(context).pop(
      GeocodedAddress(
        coordinates: point,
        displayLabel: label ??
            '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
      ),
    );
  }

  Widget _searchPanel(BuildContext context, {required bool showMatch}) {
    final t = context.l10n;
    final city = AppField(
      label: t.settingsHomeAddressCity,
      child: TextField(
      key: const ValueKey('location-city-search'),
      controller: _city,
      enabled: !_searching && !_confirming,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _searchCity(),
      ),
    );
    final country = AppField(
      label: t.settingsHomeAddressCountry,
      child: TextField(
      key: const ValueKey('location-country-search'),
      controller: _country,
      enabled: !_searching && !_confirming,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _searchCity(),
      ),
    );
    final matched = _matched;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LayoutBuilder(builder: (context, box) {
          if (box.maxWidth < MediaQuery.textScalerOf(context).scale(300)) {
            return Column(children: [city, const SizedBox(height: AppSpacing.sm), country]);
          }
          return Row(children: [Expanded(flex: 3, child: city), const SizedBox(width: AppSpacing.sm), Expanded(flex: 2, child: country)]);
        }),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          key: const ValueKey('location-search-city'),
          onPressed: _searching || _confirming ? null : _searchCity,
          icon: _searching ? const PetLoader.small() : const Icon(Icons.search_rounded),
          label: Text(_searching ? t.settingsHomeAddressSearching : t.settingsLocationSearchCity),
        ),
        if (_error != null) Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Text(_error!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.danger)),
        ),
        if (showMatch && matched != null) _matchCard(matched),
        const SizedBox(height: AppSpacing.sm),
        Text(t.settingsLocationPickerHint, style: AppTextStyles.bodySmall),
      ]),
    );
  }

  Widget _matchCard(GeocodedAddress matched) => Container(
    key: const ValueKey('location-search-match'),
    margin: const EdgeInsets.only(top: AppSpacing.sm),
    padding: const EdgeInsets.all(AppSpacing.sm),
    decoration: BoxDecoration(
      color: AppColors.secondarySoft,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(children: [
      Icon(Icons.location_on_outlined, color: AppColors.secondaryStrong),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (matched.city != null && matched.city!.isNotEmpty)
          Text(matched.city!, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
        Text(matched.displayLabel, style: AppTextStyles.bodySmall),
      ])),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final matched = _matched;
    final size = MediaQuery.sizeOf(context);
    final belowMapMatch = !keyboard && matched != null && size.width >= 360 && size.height >= 650 &&
        matched.displayLabel.length <= 120 && MediaQuery.textScalerOf(context).scale(14) <= 19
        ? matched : null;
    // Once a short result is matched on an ordinary phone, use a bounded
    // map preview above the genuine result instead of filling the entire
    // remaining screen. Keep the larger flexible pan area in narrow,
    // keyboard, large-text and unmatched states.
    final boundedMatchMap = belowMapMatch != null && size.width <= 500 &&
        MediaQuery.textScalerOf(context).scale(14) <= 16;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: context.l10n.settingsLocationChooseTitle),
      body: SafeArea(
        child: Column(children: [
            Flexible(
              flex: keyboard ? 1 : 3,
              fit: keyboard ? FlexFit.tight : FlexFit.loose,
              child: SingleChildScrollView(child: _searchPanel(context, showMatch: belowMapMatch == null)),
            ),
            if (!keyboard) ...[
              Flexible(
                flex: 4,
                fit: boundedMatchMap ? FlexFit.loose : FlexFit.tight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  child: ConstrainedBox(
                    constraints: boundedMatchMap
                        ? const BoxConstraints(maxHeight: 264)
                        : const BoxConstraints(),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: IgnorePointer(
                        ignoring: _searching || _confirming,
                        child: CenterPinMapPicker(
                          key: ValueKey(_mapRevision),
                          initialPosition: _position,
                          initialZoom: _matched == null ? 16 : 13,
                          onCenterChanged: _onCenterChanged,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (belowMapMatch != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  child: _matchCard(belowMapMatch),
                ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('location-confirm-point'),
                    onPressed: _confirming || _searching ? null : _confirm,
                    child: _confirming ? const PetLoader.small() : Text(context.l10n.settingsLocationPickerConfirm),
                  ),
                ),
              ),
            ],
        ]),
      ),
    );
  }
}
