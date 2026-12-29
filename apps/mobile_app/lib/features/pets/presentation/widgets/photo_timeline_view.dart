import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../data/pet_photo_repository.dart';
import '../../domain/pet_video_rules.dart';

/// Fixed layout of the timeline. Every height is derived from these and the
/// photo counts, so scroll offsets are exact rather than estimated.
const timelineColumns = 2;
const timelineTileSpacing = AppSpacing.sm;
const timelineTileAspectRatio = 1.4;
const timelineHeaderHeight = 28.0;
const timelineSectionGap = AppSpacing.lg;
const timelineTopPadding = AppSpacing.md;
const timelineLeftPadding = AppSpacing.lg;
const timelineRightPadding = AppSpacing.xl;

/// Height of one section's grid: [timelineColumns] rectangular tiles per row.
double timelineGridHeight(int photoCount, double contentWidth) {
  if (photoCount == 0) return 0;
  final tile = (contentWidth - (timelineColumns - 1) * timelineTileSpacing) / timelineColumns;
  final rows = (photoCount + timelineColumns - 1) ~/ timelineColumns;
  return rows * tile / timelineTileAspectRatio + (rows - 1) * timelineTileSpacing;
}

/// Top offset of every section, in list order, measured from the top of the
/// list (padding included). The last entry is the end of the last section.
List<double> timelineSectionOffsets(List<int> photoCounts, double viewportWidth,
    {double headerHeight = timelineHeaderHeight, double leftPadding = timelineLeftPadding}) {
  final contentWidth = viewportWidth - leftPadding - timelineRightPadding;
  final offsets = <double>[];
  var y = timelineTopPadding;
  for (final count in photoCounts) {
    offsets.add(y);
    y += headerHeight + timelineGridHeight(count, contentWidth) + timelineSectionGap;
  }
  offsets.add(y);
  return offsets;
}

/// The section whose top is the last one at or above [offset].
int timelineSectionAt(List<double> offsets, double offset) {
  var low = 0;
  var high = offsets.length - 2;
  if (high < 0) return 0;
  while (low < high) {
    final mid = (low + high + 1) ~/ 2;
    if (offsets[mid] <= offset) {
      low = mid;
    } else {
      high = mid - 1;
    }
  }
  return low;
}

/// Photos grouped by the local day they were taken, newest first, with a
/// heading per day and a scrubber on the right. Shared by a pet's gallery and
/// the folders in Attività.
class PhotoTimelineView extends StatefulWidget {
  const PhotoTimelineView({
    required this.photos,
    required this.onOpen,
    this.onLongPress,
    this.captionFor,
    this.leftPadding = timelineLeftPadding,
    super.key,
  });

  final List<PetPhotoEntry> photos;
  final void Function(PetPhotoEntry photo) onOpen;
  final void Function(PetPhotoEntry photo)? onLongPress;

  /// Short text laid over a thumbnail ("Passeggiata del 07/10/26"), or null
  /// for none. Drawn inside the square tile, so the timeline's exact
  /// section heights are unaffected.
  final String? Function(PetPhotoEntry photo)? captionFor;
  final double leftPadding;

  @override
  State<PhotoTimelineView> createState() => _PhotoTimelineViewState();
}

class _PhotoTimelineViewState extends State<PhotoTimelineView> {
  static const _labelLinger = Duration(seconds: 2);

  final _scroll = ScrollController();
  late List<PhotoDayGroup> _groups = groupPhotosByDay(widget.photos);
  String? _scrubLabel;
  Timer? _hideLabel;

  @override
  void didUpdateWidget(covariant PhotoTimelineView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photos != widget.photos) _groups = groupPhotosByDay(widget.photos);
  }

  @override
  void dispose() {
    _hideLabel?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// [fraction] is the drag position on the scrubber, 0 at the top, 1 at the
  /// bottom. It maps to the scroll offset exactly, and the label names the
  /// month of the section that offset falls in.
  void _scrubTo(double fraction, double viewportWidth, double headerHeight) {
    if (_groups.isEmpty || !_scroll.hasClients) return;
    final target = fraction.clamp(0.0, 1.0) * _scroll.position.maxScrollExtent;
    final offsets = timelineSectionOffsets(
      [for (final group in _groups) group.photos.length],
      viewportWidth,
      headerHeight: headerHeight,
      leftPadding: widget.leftPadding,
    );
    final section = timelineSectionAt(offsets, target);
    _scroll.jumpTo(target);
    _hideLabel?.cancel();
    setState(() => _scrubLabel = _groups[section].monthLabel);
  }

  void _releaseScrub() {
    _hideLabel?.cancel();
    _hideLabel = Timer(_labelLinger, () {
      if (mounted) setState(() => _scrubLabel = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final contentWidth = width - widget.leftPadding - timelineRightPadding;
        // Match the gallery's serif section hierarchy. Measure actual localized
        // labels at the active text scale; use the same height in the native
        // list and scrubber calculations so dates are never clipped at 2×.
        final dayStyle = AppTextStyles.title;
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.localeOf(context),
        );
        var headerHeight = timelineHeaderHeight;
        for (final group in _groups) {
          painter.text = TextSpan(text: group.label, style: dayStyle);
          painter.layout(maxWidth: contentWidth);
          headerHeight = math.max(headerHeight, painter.height + AppSpacing.xs);
        }
        painter.dispose();
        return Stack(
          children: [
            ListView.builder(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(
                widget.leftPadding,
                timelineTopPadding,
                timelineRightPadding,
                AppSpacing.xxl,
              ),
              itemCount: _groups.length,
              itemBuilder: (context, index) {
                final group = _groups[index];
                return SizedBox(
                  height: headerHeight +
                      timelineGridHeight(group.photos.length, contentWidth) +
                      timelineSectionGap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: headerHeight,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Semantics(
                            key: ValueKey('timeline-day-${group.label}'),
                            header: true,
                            child: Text(group.label, style: dayStyle),
                          ),
                        ),
                      ),
                      GridView.count(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: timelineColumns,
                        childAspectRatio: timelineTileAspectRatio,
                        mainAxisSpacing: timelineTileSpacing,
                        crossAxisSpacing: timelineTileSpacing,
                        children: [
                          for (final photo in group.photos)
                            PhotoThumb(
                              key: ValueKey(photo.storagePath),
                              photo: photo,
                              caption: widget.captionFor?.call(photo),
                              onTap: () => widget.onOpen(photo),
                              onLongPress: widget.onLongPress == null
                                  ? null
                                  : () => widget.onLongPress!(photo),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: AppSpacing.xxxl,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragStart: (d) => _scrubTo(d.localPosition.dy / height, width, headerHeight),
                onVerticalDragUpdate: (d) => _scrubTo(d.localPosition.dy / height, width, headerHeight),
                onVerticalDragEnd: (_) => _releaseScrub(),
                onVerticalDragCancel: _releaseScrub,
                onTapDown: (d) => _scrubTo(d.localPosition.dy / height, width, headerHeight),
                onTapUp: (_) => _releaseScrub(),
                child: Align(
                  alignment: Alignment.topRight,
                  child: _scrubLabel == null
                      ? const SizedBox.shrink()
                      : Container(
                          margin: const EdgeInsets.only(top: AppSpacing.xl, right: AppSpacing.sm),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            _scrubLabel!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Two-column, month-grouped gallery. The existing day timeline and scrubber
/// remain available; this view uses the same media and actions, not a second store.
class PhotoMonthGrid extends StatelessWidget {
  const PhotoMonthGrid({
    required this.photos,
    required this.onOpen,
    this.onLongPress,
    this.captionFor,
    this.horizontalPadding = AppSpacing.page,
    super.key,
  });

  final List<PetPhotoEntry> photos;
  final void Function(PetPhotoEntry) onOpen;
  final void Function(PetPhotoEntry)? onLongPress;
  final String? Function(PetPhotoEntry)? captionFor;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final groups = groupPhotosByMonth(photos);
    return CustomScrollView(
      slivers: [
        for (final group in groups) ...[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding, AppSpacing.md, horizontalPadding, AppSpacing.sm,
            ),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                header: true,
                child: Text(group.monthLabel, style: AppTextStyles.title),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1.4,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final photo = group.photos[index];
                  return Semantics(
                    label: photoDayLabel(photo.createdAt.toLocal()),
                    button: true,
                    child: PhotoThumb(
                      key: ValueKey(photo.storagePath),
                      photo: photo,
                      caption: captionFor?.call(photo),
                      onTap: () => onOpen(photo),
                      onLongPress: onLongPress == null ? null : () => onLongPress!(photo),
                    ),
                  );
                },
                childCount: group.photos.length,
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
      ],
    );
  }
}

/// Groups by upload month, preserving the existing chronological ordering.
/// Upload time is not presented as the shooting time.
List<PhotoDayGroup> groupPhotosByMonth(List<PetPhotoEntry> photos) {
  final groups = <PhotoDayGroup>[];
  for (final day in groupPhotosByDay(photos)) {
    if (groups.isEmpty || groups.last.monthLabel != day.monthLabel) {
      groups.add(PhotoDayGroup(day.monthLabel, day.monthLabel, []));
    }
    groups.last.photos.addAll(day.photos);
  }
  return groups;
}

/// One square thumbnail. Bytes load on first build, so a long list only pays
/// for the photos on screen.
class PhotoThumb extends StatefulWidget {
  const PhotoThumb({
    required this.photo,
    required this.onTap,
    this.onLongPress,
    this.caption,
    super.key,
  });

  final PetPhotoEntry photo;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? caption;

  @override
  State<PhotoThumb> createState() => _PhotoThumbState();
}

class _PhotoThumbState extends State<PhotoThumb> {
  // A video is never downloaded for the grid: it gets a play tile instead
  // (no poster frame without a native thumbnail plugin).
  late final Future<Uint8List?>? _bytes =
      widget.photo.isVideo ? null : PetPhotoRepository().loadThumbnail(widget.photo.storagePath);

  @override
  Widget build(BuildContext context) {
    if (widget.photo.isVideo) {
      return InkWell(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          child: _withCaption(
            _VideoTile(durationSeconds: widget.photo.durationSeconds),
            // The video's length sits bottom-right: the caption goes on top.
            atTop: true,
          ),
        ),
      );
    }
    return InkWell(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      borderRadius: BorderRadius.circular(AppRadii.medium),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        child: FutureBuilder<Uint8List?>(
          future: _bytes,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ColoredBox(
                color: AppColors.surfaceElevated,
                child: Center(child: PetLoader.small()),
              );
            }
            final bytes = snapshot.data;
            if (bytes == null) {
              return ColoredBox(
                color: AppColors.surfaceElevated,
                child: Icon(Icons.broken_image_outlined, color: AppColors.mutedText),
              );
            }
            return _withCaption(ColoredBox(
              color: AppColors.mediaThumbnailBacking,
              child: Image.memory(bytes, fit: BoxFit.cover, cacheWidth: 512),
            ));
          },
        ),
      ),
    );
  }

  Widget _withCaption(Widget tile, {bool atTop = false}) {
    final caption = widget.caption;
    if (caption == null) return tile;
    return Stack(
      fit: StackFit.expand,
      children: [
        tile,
        Positioned(
          left: 0,
          right: 0,
          top: atTop ? 0 : null,
          bottom: atTop ? null : 0,
          child: PhotoCaptionStrip(caption),
        ),
      ],
    );
  }
}

/// Dark strip with a paw and [text], shrunk to fit a third of the screen.
class PhotoCaptionStrip extends StatelessWidget {
  const PhotoCaptionStrip(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.scrim,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.pets_rounded, size: 12, color: AppColors.onMedia),
              const SizedBox(width: 3),
              Text(
                text,
                maxLines: 1,
                style: AppTextStyles.caption.copyWith(color: AppColors.onMedia),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dark tile with a play button and the length, standing in for a video's
/// first frame.
class _VideoTile extends StatelessWidget {
  const _VideoTile({this.durationSeconds});

  final int? durationSeconds;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.petsMediaVideoSemantics,
      child: ColoredBox(
        color: AppColors.primary,
        child: Stack(
          children: [
            const Center(
              child: Icon(Icons.play_circle_fill_rounded, size: 40, color: AppColors.onMediaMuted),
            ),
            if (durationSeconds != null)
              Positioned(
                right: AppSpacing.xs,
                bottom: AppSpacing.xs,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.scrim,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    petVideoDurationLabel(durationSeconds!),
                    style: AppTextStyles.caption.copyWith(color: AppColors.onMedia),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PhotoDayGroup {
  PhotoDayGroup(this.label, this.monthLabel, this.photos);

  final String label;
  final String monthLabel;
  final List<PetPhotoEntry> photos;
}

/// Groups by the local day of [PetPhotoEntry.createdAt], newest day first.
List<PhotoDayGroup> groupPhotosByDay(List<PetPhotoEntry> photos) {
  final sorted = [...photos]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final groups = <PhotoDayGroup>[];
  String? currentKey;
  for (final photo in sorted) {
    final local = photo.createdAt.toLocal();
    final key = '${local.year}-${local.month}-${local.day}';
    if (key != currentKey) {
      currentKey = key;
      groups.add(PhotoDayGroup(
        photoDayLabel(local),
        '${appLongMonths()[local.month - 1]} ${local.year}',
        [],
      ));
    }
    groups.last.photos.add(photo);
  }
  return groups;
}

String photoDayLabel(DateTime local) => '${local.day} ${appLongMonths()[local.month - 1]} ${local.year}';
