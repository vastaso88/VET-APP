import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../../design_system/tokens/app_colors.dart';
import '../../../shared/maps/map_tiles.dart';
import '../../../shared/maps/map_point_pin.dart';
import '../domain/coordinates.dart';
import '../../../shared/maps/map_attribution.dart';

/// A point picked by panning an OpenStreetMap map under a fixed pin at its
/// centre, with the map credit visible. Shared by "Segnala un luogo mancante"
/// and the home-address picker in Impostazioni: each screen keeps its own
/// saving, validation and sending, and only learns where the centre is.
///
/// [onCenterChanged] is called every time the map moves, with the new centre;
/// the screen keeps the last one and uses it when the owner confirms. It is not
/// called at the start: until the map moves the centre is [initialPosition].
class CenterPinMapPicker extends StatefulWidget {
  const CenterPinMapPicker({
    super.key,
    required this.initialPosition,
    required this.onCenterChanged,
    this.initialZoom = 16,
  });

  final Coordinates initialPosition;
  final ValueChanged<Coordinates> onCenterChanged;
  final double initialZoom;

  /// The credit OpenStreetMap's licence asks to show.
  static const attribution = kOsmAttribution;

  @override
  State<CenterPinMapPicker> createState() => _CenterPinMapPickerState();
}

class _CenterPinMapPickerState extends State<CenterPinMapPicker> {
  final _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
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
          ],
        ),
        // Use the same outlined map symbol as Radar. Its painted tip is
        // at the exact map centre, and the camera still moves underneath.
        IgnorePointer(
          child: Transform.translate(
            offset: const Offset(0, -18),
            child: MapPointPin(
              key: const ValueKey('map-picker-fixed-pin'),
              fill: AppColors.map.primary,
              outline: AppColors.map.onPrimary,
              ink: AppColors.map.onPrimary,
              icon: Icons.gps_fixed,
            ),
          ),
        ),
      ],
    );
  }
}
