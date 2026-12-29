import 'dart:typed_data';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/date_formats.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/data/pet_photo_repository.dart';
import '../../../pets/presentation/pages/pet_gallery_page.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../domain/photo_walk_match.dart';
import '../../domain/walk_photo_pins.dart';
import '../../domain/walk_route_markers.dart';
import '../../domain/walk_route_segments.dart';
import '../../domain/walk_session.dart';
import '../walk_labels.dart';
import '../widgets/walk_map_style.dart';
import '../widgets/walk_route_markers_layer.dart';
import '../../../../shared/widgets/page_header.dart';

/// The pet's photo rows, for the pins on the map.
typedef WalkPhotosLoader = Future<List<PetPhotoEntry>> Function(String petId);

Future<List<PetPhotoEntry>> _loadPetPhotos(String petId) => PetPhotoRepository().list(petId);

/// Full-screen view of one completed walk from the history (owner request,
/// 2026-09-30: tapping a history card's map thumbnail used to do nothing).
/// Pause count is derived from the route's segment breaks
/// (walk_route_segments.dart) rather than a separately-stored counter -
/// every pause produces exactly one break, so segments.length - 1 is always
/// consistent with the route that's actually drawn.
///
/// Photos taken during the walk appear on the map where the walker was at that
/// moment (owner request, 2026-10-12): a photo's own GPS is stripped for
/// privacy, so the place comes from the route at the shooting time. Tapping a
/// pin opens the photo.
class WalkDetailPage extends StatefulWidget {
  const WalkDetailPage({
    super.key,
    required this.walk,
    required this.petName,
    this.photosLoader = _loadPetPhotos,
  });

  final WalkSession walk;
  final String petName;
  final WalkPhotosLoader photosLoader;

  @override
  State<WalkDetailPage> createState() => _WalkDetailPageState();
}

class _WalkDetailPageState extends State<WalkDetailPage> {
  Map<String, PetPhotoEntry> _photosById = const {};
  List<WalkPhotoPin> _pins = const [];

  @override
  void initState() {
    super.initState();
    _loadPins();
  }

  Future<void> _loadPins() async {
    try {
      final photos = [
        for (final photo in await widget.photosLoader(widget.walk.petId))
          if (!photo.isVideo) photo,
      ];
      if (!mounted) return;
      setState(() {
        _photosById = {for (final photo in photos) photo.id: photo};
        _pins = walkPhotoPins(
          widget.walk,
          [for (final photo in photos) (id: photo.id, takenAt: photo.takenAt)],
        );
      });
    } catch (_) {
      // Pins are an extra: the walk looks the same without them.
    }
  }

  void _openPhoto(WalkPhotoPin pin) {
    final photo = _photosById[pin.photoId];
    if (photo == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PetPhotoViewerPage(
          storagePath: photo.storagePath,
          caption: walkPhotoLabel(widget.walk),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final walk = widget.walk;
    final segments = splitRouteIntoSegments(walk.route);
    final pauseCount = segments.isEmpty ? 0 : segments.length - 1;
    final markers = computeWalkRouteMarkers(walk.route, isFinished: true);
    final pet = PetDemoStore.instance.byId(walk.petId);
    final pace = walkPace(walk.distanceMeters, walk.durationSeconds ?? walkActiveDurationSeconds(walk));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(
        title: context.l10n.walksPageTitle(widget.petName),
        badge: pet == null ? null : PetRingAvatar(pet: pet, size: PetRingAvatar.headerSize),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth - 2 * AppSpacing.page;
            final mapHeight = math.min(
              (constraints.maxHeight * 0.44).clamp(180.0, 340.0).toDouble(),
              (width * 0.62).clamp(180.0, 340.0).toDouble(),
            );
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final columns = scale > 1.5 ? 1 : (width >= 640 ? 4 : width >= 320 && scale <= 1.2 ? 3 : 2);
            final statWidth = (width - (columns - 1) * AppSpacing.sm) / columns;
            final photoColumns = scale > 1.5 || width < 310 ? 1 : (width >= 640 ? 3 : 2);
            final photoWidth = (width - (photoColumns - 1) * AppSpacing.sm) / photoColumns;
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.page),
              children: [
                Text(formatAppDate(walk.startedAt, 'd MMM y · HH:mm'), style: AppTextStyles.bodySmall),
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.large),
                  child: SizedBox(
                    height: mapHeight,
                    child: _WalkDetailMap(
                      segments: segments,
                      markers: markers,
                      pins: _pins,
                      photosById: _photosById,
                      onOpenPhoto: _openPhoto,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final stat in [
                      _StatColumn(
                        key: const ValueKey('walk-detail-distance'),
                        label: context.l10n.walksStatDistance,
                        value: walkDistanceLabel(walk.distanceMeters),
                      ),
                      _StatColumn(
                        key: const ValueKey('walk-detail-duration'),
                        label: context.l10n.walksStatDuration,
                        value: walkDurationLabel(walk.durationSeconds),
                      ),
                      if (pace != null)
                        _StatColumn(key: const ValueKey('walk-average-pace'),
                          label: '${context.l10n.walksStatPace} · ${pace.$2}', value: pace.$1),
                      if (pauseCount > 0)
                        _StatColumn(
                          label: context.l10n.walksStatPauses(pauseCount),
                          value: '$pauseCount · ${walkDurationLabel(walk.pausedSeconds)}',
                        ),
                    ])
                      SizedBox(width: statWidth, child: stat),
                  ],
                ),
                if (_pins.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  // Count the same actual mapped photos in their own section.
                  // A fourth standalone statistic needlessly displaced the
                  // usable photo preview on an ordinary phone.
                  Row(
                    children: [
                      Expanded(child: Text(context.l10n.walksStatPhotos, style: AppTextStyles.heading)),
                      Text('${_pins.length}', key: const ValueKey('walk-photo-count'),
                        style: AppTextStyles.bodySmall),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final pin in _pins)
                        if (_photosById[pin.photoId] case final photo?)
                          SizedBox(
                            key: ValueKey('walk-photo-preview-${pin.photoId}'),
                            width: photoWidth,
                            child: _WalkPhotoPreview(
                              photo: photo,
                              onTap: () => _openPhoto(pin),
                            ),
                          ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    // The completed-walk summary uses the same unframed factual metrics as
    // the walk controls. Keep the existing adaptive columns and unit labels.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTextStyles.title.copyWith(
            fontFamily: AppTextStyles.sans,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

/// The same owner-authorized photos as the map pins, with a second reachable
/// entry point that does not require tapping small markers on a map.
class _WalkPhotoPreview extends StatefulWidget {
  const _WalkPhotoPreview({required this.photo, required this.onTap});
  final PetPhotoEntry photo;
  final VoidCallback onTap;

  @override
  State<_WalkPhotoPreview> createState() => _WalkPhotoPreviewState();
}

class _WalkPhotoPreviewState extends State<_WalkPhotoPreview> {
  late Future<Uint8List?> _thumbnail =
      PetPhotoRepository().loadThumbnail(widget.photo.storagePath);

  @override
  void didUpdateWidget(covariant _WalkPhotoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photo.storagePath != widget.photo.storagePath) {
      _thumbnail = PetPhotoRepository().loadThumbnail(widget.photo.storagePath);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: context.l10n.petsDetailGalleryTooltip,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.large),
          child: Material(
            color: AppColors.mediaDetailBacking,
            child: InkWell(
              onTap: widget.onTap,
              child: AspectRatio(
                aspectRatio: 1.4,
                child: FutureBuilder<Uint8List?>(
                  future: _thumbnail,
                  builder: (context, snapshot) => snapshot.data == null
                      ? Icon(Icons.photo_outlined, color: AppColors.map.text)
                      : Image.memory(snapshot.data!, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ),
      );
}

class _WalkDetailMap extends StatelessWidget {
  const _WalkDetailMap({
    required this.segments,
    required this.markers,
    required this.pins,
    required this.photosById,
    required this.onOpenPhoto,
  });

  final List<List<RoutePoint>> segments;
  final WalkRouteMarkers markers;
  final List<WalkPhotoPin> pins;
  final Map<String, PetPhotoEntry> photosById;
  final void Function(WalkPhotoPin pin) onOpenPhoto;

  static const latlong.LatLng _fallbackCenter = latlong.LatLng(45.4642, 9.1900);

  @override
  Widget build(BuildContext context) {
    final allPoints = [
      for (final segment in segments)
        for (final point in segment) latlong.LatLng(point.coordinates.latitude, point.coordinates.longitude),
    ];

    return FlutterMap(
      options: allPoints.isEmpty
          ? const MapOptions(initialCenter: _fallbackCenter, initialZoom: 15)
          : MapOptions(
              initialCameraFit: CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(allPoints),
                padding: const EdgeInsets.all(48),
              ),
            ),
      children: [
        buildWalkTileLayer(),
        PolylineLayer(
          polylines: [
            for (final segment in segments)
              if (segment.length >= 2)
                Polyline(
                  points: segment
                      .map((point) => latlong.LatLng(point.coordinates.latitude, point.coordinates.longitude))
                      .toList(),
                  color: AppColors.map.primary,
                  strokeWidth: 4,
                ),
          ],
        ),
        buildWalkRouteMarkersLayer(markers),
        if (pins.isNotEmpty)
          MarkerLayer(
            markers: [
              for (final pin in pins)
                Marker(
                  point: latlong.LatLng(pin.at.latitude, pin.at.longitude),
                  width: 50,
                  height: 50,
                  child: WalkPhotoPinMarker(
                    key: ValueKey('walk-photo-pin-${pin.photoId}'),
                    storagePath: photosById[pin.photoId]?.storagePath,
                    onTap: () => onOpenPhoto(pin),
                  ),
                ),
            ],
          ),
        buildWalkMapAttribution(),
      ],
    );
  }
}

/// A round thumbnail on the map with a white rim and a small camera badge;
/// the whole thing is the tap target for opening the photo.
class WalkPhotoPinMarker extends StatefulWidget {
  const WalkPhotoPinMarker({required this.storagePath, required this.onTap, super.key});

  final String? storagePath;
  final VoidCallback onTap;

  @override
  State<WalkPhotoPinMarker> createState() => _WalkPhotoPinMarkerState();
}

class _WalkPhotoPinMarkerState extends State<WalkPhotoPinMarker> {
  late final Future<Uint8List?> _bytes = widget.storagePath == null
      ? Future<Uint8List?>.value(null)
      : PetPhotoRepository().loadBytes(widget.storagePath!);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.walksPhotoPinSemantics,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.mediaDetailBacking,
                border: Border.all(color: AppColors.onMedia, width: 3),
                boxShadow: const [BoxShadow(color: AppColors.scrimSoft, blurRadius: 4)],
              ),
              clipBehavior: Clip.antiAlias,
              child: FutureBuilder<Uint8List?>(
                future: _bytes,
                builder: (context, snapshot) {
                  final bytes = snapshot.data;
                  if (bytes == null) {
                    return Icon(Icons.photo_camera_rounded, size: 20, color: AppColors.map.text);
                  }
                  return Image.memory(bytes, fit: BoxFit.cover, cacheWidth: 120);
                },
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.map.secondaryStrong, shape: BoxShape.circle),
                child: Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(Icons.photo_camera_rounded, size: 10, color: AppColors.onMedia),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
