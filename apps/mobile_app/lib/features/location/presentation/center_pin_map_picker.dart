import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/maps/map_attribution.dart';
import '../../../shared/maps/map_tiles.dart';
import '../../../shared/maps/north_up_button.dart';
import '../../../shared/widgets/pet_loader.dart';
import '../data/device_location_service.dart';
import '../domain/coordinates.dart';
import 'location_failure_message.dart';

/// A point picked by panning an OpenStreetMap map under a fixed pin at its
/// centre, with the map credit visible. Shared by "Segnala un luogo mancante"
/// and the home-address picker in Impostazioni: each screen keeps its own
/// saving, validation and sending, and only learns where the centre is.
///
/// [onCenterChanged] is called every time the map moves, with the new centre;
/// the screen keeps the last one and uses it when the owner confirms. It is not
/// called at the start: until the map moves the centre is [initialPosition].
///
/// A button brings the map to where the phone is now (the owner, 28 December 2026).
/// The position is read only on that tap and only moves the map: nothing is saved or
/// sent until the screen's own confirmation.
class CenterPinMapPicker extends StatefulWidget {
  const CenterPinMapPicker({
    super.key,
    required this.initialPosition,
    required this.onCenterChanged,
    this.initialZoom = 16,
    this.locationSampler = const GeolocatorLocationSampler(),
  });

  final Coordinates initialPosition;
  final ValueChanged<Coordinates> onCenterChanged;
  final double initialZoom;

  /// Injectable for tests.
  final LocationSampler locationSampler;

  /// The credit OpenStreetMap's licence asks to show.
  static const attribution = kOsmAttribution;

  @override
  State<CenterPinMapPicker> createState() => _CenterPinMapPickerState();
}

class _CenterPinMapPickerState extends State<CenterPinMapPicker> {
  final _mapController = MapController();
  bool _locating = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _centerOnMe() async {
    setState(() => _locating = true);
    final result = await widget.locationSampler.requestCurrentPosition();
    if (!mounted) return;
    setState(() => _locating = false);
    if (result.coordinates case final here?) {
      final zoom = _mapController.camera.zoom;
      _mapController.move(
        latlong.LatLng(here.latitude, here.longitude),
        // Close enough to tell the house, never farther than the owner already is.
        zoom < widget.initialZoom ? widget.initialZoom : zoom,
      );
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          SnackBar(content: Text(locationFailureMessage(context.l10n, result.failure!))));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: latlong.LatLng(
              widget.initialPosition.latitude,
              widget.initialPosition.longitude,
            ),
            initialZoom: widget.initialZoom,
            onPositionChanged: (camera, _) => widget.onCenterChanged(
              Coordinates(
                latitude: camera.center.latitude,
                longitude: camera.center.longitude,
              ),
            ),
          ),
          children: [
            quokkaTileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
            const QuokkaMapAttribution(),
            const NorthUpButton(),
          ],
        ),
        // Fixed pin at the center: the map moves under it. The padding lifts
        // the icon so its tip, not its middle, marks the spot.
        IgnorePointer(
          child: Padding(
            padding: EdgeInsets.only(bottom: 36),
            child: Icon(Icons.location_on, size: 44, color: AppColors.map.danger),
          ),
        ),
        // Above the map credit, which stays visible (OSM policy).
        Positioned(
          bottom: AppSpacing.md + kMapAttributionHeight,
          right: AppSpacing.md,
          child: FloatingActionButton.small(
            heroTag: null,
            tooltip: context.l10n.mapCenterOnMe,
            onPressed: _locating ? null : _centerOnMe,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.primary,
            elevation: 3,
            child: _locating
                ? const PetLoader.small()
                : const Icon(Icons.my_location_rounded),
          ),
        ),
      ],
    );
  }
}
