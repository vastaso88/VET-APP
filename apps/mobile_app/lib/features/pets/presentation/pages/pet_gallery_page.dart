
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/outline_icon_button.dart';

import '../../../../app/launch/route_restoration.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../widgets/photo_timeline_view.dart';

import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/auth/current_owner.dart';
import '../../../dog_walks/data/dog_walks_repository.dart';
import '../../../dog_walks/domain/photo_walk_match.dart';
import '../../../dog_walks/domain/walk_session.dart';
import '../../data/pet_demo_store.dart';
import '../../data/pet_media_capture.dart';
import '../../data/pet_media_importer.dart';
import '../../data/pet_photo_repository.dart';
import '../../domain/pet_models.dart';
import '../../domain/pet_video_rules.dart';
import '../widgets/pets_scaffold.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../widgets/pet_avatar.dart';

/// Every photo and short video of one pet, newest first: profile pictures
/// saved over time plus anything imported from the gallery or recorded here.
class PetGalleryPage extends StatefulWidget {
  const PetGalleryPage({required this.pet, this.startAdding = false, this.initialGrid = true,
    this.photosLoader, super.key});

  final PetProfile pet;

  /// Opens with the ways to add a photo.
  final bool startAdding;
  final bool initialGrid;

  /// Read-only injection for the local visual fixture; existing mutations still
  /// use the owner-scoped repository.
  final Future<List<PetPhotoEntry>> Function(String petId)? photosLoader;

  @override
  State<PetGalleryPage> createState() => _PetGalleryPageState();
}

class _PetGalleryPageState extends State<PetGalleryPage> {
  final _repository = PetPhotoRepository();
  late Future<List<PetPhotoEntry>> _photosFuture = _load();
  bool _busy = false;
  late bool _grid = widget.initialGrid;

  /// This pet's walks, for the "Passeggiata del ..." captions. Empty until
  /// loaded (or for a pet that never walks): photos just show no caption.
  List<WalkSession> _walks = const [];

  @override
  void initState() {
    super.initState();
    _loadWalks();
    PetPhotoRepository.changes.addListener(_onPhotosChanged);
    if (widget.startAdding && !_readOnly) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showAddSheet();
      });
    }
  }

  @override
  void dispose() {
    PetPhotoRepository.changes.removeListener(_onPhotosChanged);
    _capture.dispose();
    super.dispose();
  }

  Future<void> _loadWalks() async {
    try {
      // Captions only need the dates: no GPS routes.
      final walks = await DogWalksRepository().loadWalkSummaries(resolveCurrentOwnerId());
      if (!mounted) return;
      setState(() {
        _walks = [
          for (final walk in walks)
            if (walk.petId == widget.pet.id && walk.status != WalkStatus.discarded) walk,
        ];
      });
    } catch (_) {
      // Captions are a nicety: the gallery works the same without them.
    }
  }

  /// "Passeggiata del 07/10/26" when the photo was taken during one of this
  /// pet's walks (owner request, 2026-10-07); null otherwise or when the
  /// shooting time is unknown.
  String? _walkCaption(PetPhotoEntry photo) {
    final takenAt = photo.takenAt;
    if (takenAt == null || _walks.isEmpty) return null;
    final walk = walkForPhoto(takenAt, _walks);
    return walk == null ? null : walkPhotoLabel(walk);
  }

  /// The shared camera / import flow (also behind the walk's camera button):
  /// its progress drives the overlay below.
  late final PetMediaCapture _capture = PetMediaCapture()..addListener(_onCaptureChanged);

  void _onCaptureChanged() {
    if (mounted) setState(() {});
  }

  PetProfile get _pet =>
      PetDemoStore.instance.list().where((p) => p.id == widget.pet.id).firstOrNull ?? widget.pet;

  /// A pet in Ricordi: photos and videos are looked at, never added,
  /// deleted or made the profile photo (docs/product/17_ricordi_animali.md).
  /// Read from the store too, so a page reopened after a restart agrees.
  bool get _readOnly =>
      widget.pet.isMemorial || (PetDemoStore.instance.byId(widget.pet.id)?.isMemorial ?? false);

  Future<List<PetPhotoEntry>> _load() async {
    final photos = await (widget.photosLoader?.call(widget.pet.id) ?? _repository.list(widget.pet.id));
    final profilePath = _pet.photoPath;
    if (profilePath != null && photos.every((p) => p.storagePath != profilePath)) {
      // A profile photo saved before the gallery existed has no pet_photos row.
      return [
        PetPhotoEntry(
          id: 'profile',
          petId: widget.pet.id,
          storagePath: profilePath,
          createdAt: DateTime.now(),
          isProfile: true,
        ),
        ...photos,
      ];
    }
    return photos;
  }

  /// A photo added, removed or changed anywhere (the walk's camera, another
  /// screen) shows here at once.
  void _onPhotosChanged() {
    if (mounted) _reload();
  }

  void _reload() {
    setState(() {
      _photosFuture = _load();
    });
  }

  /// Runs one of the capture actions, then confirms it and refreshes the grid.
  Future<void> _runCapture(Future<PetMediaImportResult?> Function() action) async {
    final result = await action();
    if (!mounted || result == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.confirmation(_pet.name))),
    );
    _reload();
  }

  Future<void> _importFromGallery() => _runCapture(() => _capture.importFromGallery(widget.pet.id));

  Future<void> _takePhoto() => _runCapture(() => _capture.takePhoto(widget.pet.id));

  Future<void> _recordVideo() => _runCapture(() => _capture.recordVideo(widget.pet.id));

  Future<void> _setProfile(PetPhotoEntry photo) async {
    await _run(() async {
      await _repository.setProfile(photo);
      await PetDemoStore.instance.upsert(
        _pet.copyWith(photoPath: photo.storagePath, clearPhoto: true),
      );
    });
  }

  /// By its path: earlier faces keep their mark of having been one.
  bool _isFace(PetPhotoEntry photo) => photo.storagePath == _pet.photoPath;

  Future<void> _delete(PetPhotoEntry photo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(photo.isVideo
            ? context.l10n.petsMediaDeleteVideoTitle
            : context.l10n.petsMediaDeletePhotoTitle),
        content: Text(
          photo.isVideo
              ? context.l10n.petsMediaDeleteVideoBody
              : context.l10n.petsMediaDeletePhotoBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() async {
      final wasFace = _isFace(photo);
      await _repository.delete(photo);
      if (wasFace) {
        await PetDemoStore.instance.upsert(_pet.copyWith(clearPhoto: true));
      }
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.petsMediaOperationFailed)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _reload();
      }
    }
  }

  void _openViewer(PetPhotoEntry photo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => photo.isVideo
            ? _VideoViewerPage(storagePath: photo.storagePath, caption: _walkCaption(photo))
            : PetPhotoViewerPage(storagePath: photo.storagePath, caption: _walkCaption(photo),
              entry: photo, petName: _pet.name),
      ),
    );
  }

  void _showActions(PetPhotoEntry photo) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!_isFace(photo) && !photo.isVideo)
              ListTile(
                leading: const Icon(Icons.account_circle_outlined),
                title: Text(context.l10n.petsMediaSetAsProfile),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _setProfile(photo);
                },
              ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: AppColors.danger),
              title: Text(photo.isVideo
                  ? context.l10n.petsMediaDeleteVideoAction
                  : context.l10n.petsMediaDeletePhotoAction),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _delete(photo);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * .75),
          child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.petsMediaImportFromGallery),
              subtitle: Text(context.l10n.petsMediaImportFromGalleryHint),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _importFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(context.l10n.petsMediaTakePhoto),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _takePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam_outlined),
              title: Text(context.l10n.petsMediaRecordVideo),
              subtitle: Text(context.l10n.petsMediaRecordVideoLimit(petVideoMaxSeconds)),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _recordVideo();
              },
            ),
          ],
          ),
        ),
      ),
    );
  }

  // Remembered while open, so it can be reopened after a restart (restoration).
  @override
  Widget build(BuildContext context) {
    return RestorationMarker(
      kind: 'pet_gallery',
      args: () => {'petId': widget.pet.id},
      child: _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final pet = _pet;
    return PetsScaffold(
      // Keep the real pet context while identifying the active presentation.
      title: _grid ? context.l10n.petsMediaGalleryOf(pet.name) : context.l10n.petsMediaTimelineView,
      subtitle: _grid ? null : context.l10n.petsMediaGalleryOf(pet.name),
      onBack: () => Navigator.of(context).maybePop(),
      actions: [
        if (!_readOnly)
          FutureBuilder<List<PetPhotoEntry>>(
            future: _photosFuture,
            builder: (context, snapshot) {
              if (snapshot.data?.isNotEmpty != true) return const SizedBox.shrink();
              return IconButton(
                key: const ValueKey('gallery-add-media'),
                style: OutlineIconButton.tonalLook,
                tooltip: context.l10n.commonAdd,
                onPressed: _busy || _capture.busy ? null : _showAddSheet,
                icon: const Icon(Icons.add_a_photo_outlined),
              );
            },
          ),
      ],
      body: Stack(
        children: [
          FutureBuilder<List<PetPhotoEntry>>(
            future: _photosFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: PetLoader());
              }
              final photos = snapshot.data ?? const <PetPhotoEntry>[];
              if (photos.isEmpty) {
                return CenteredPageState(
                  child: EmptyState.figure(
                    figure: PetRingAvatar(pet: pet, size: 64),
                    text: _readOnly
                        ? context.l10n.memorialPageNoPhotos
                        : context.l10n.petsMediaGalleryEmpty,
                    padding: EmptyState.insidePage,
                    action: _readOnly
                        ? null
                        : FilledButton.icon(
                            onPressed: _busy || _capture.busy ? null : _showAddSheet,
                            icon: const Icon(Icons.add_a_photo_outlined),
                            label: Text(context.l10n.commonAdd),
                          ),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ChoiceChip(
                        key: const ValueKey('gallery-view-grid'),
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        visualDensity: VisualDensity.standard,
                        label: Text(context.l10n.petsMediaGridView),
                        selected: _grid,
                        onSelected: (_) => setState(() => _grid = true),
                      ),
                      ChoiceChip(
                        key: const ValueKey('gallery-view-timeline'),
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        visualDensity: VisualDensity.standard,
                        label: Text(context.l10n.petsMediaTimelineView),
                        selected: !_grid,
                        onSelected: (_) => setState(() => _grid = false),
                      ),
                    ],
                  ),
                  Expanded(
                    child: _grid
                        ? PhotoMonthGrid(
                            photos: photos,
                            horizontalPadding: 0,
                            onOpen: _openViewer,
                            onLongPress: _readOnly ? null : _showActions,
                            captionFor: _walkCaption,
                          )
                        : PhotoTimelineView(
                            photos: photos,
                            leftPadding: 0,
                            onOpen: _openViewer,
                            onLongPress: _readOnly ? null : _showActions,
                            captionFor: _walkCaption,
                          ),
                  ),
                ],
              );
            },
          ),
          if (_busy || _capture.busy)
            Positioned.fill(
              child: ColoredBox(
                color: AppColors.scrimSoft,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PetLoader(label: _capture.progress, color: AppColors.onMedia),
                      if (_capture.compressFraction case final fraction?) ...[
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          width: 200,
                          child: LinearProgressIndicator(
                            value: fraction,
                            color: AppColors.onMedia,
                            backgroundColor: AppColors.onMediaFaint,
                          ),
                        ),
                      ],
                      if (_capture.canCancel) ...[
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton(
                          onPressed: _capture.cancelling ? null : _capture.cancel,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.onMedia,
                            side: const BorderSide(color: AppColors.onMediaMuted),
                          ),
                          child: Text(context.l10n.commonCancel),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Fullscreen photo. Rotation is allowed here only: the app is otherwise
/// portrait-locked, so the lock is restored when the viewer closes.
class PetPhotoViewerPage extends StatefulWidget {
  const PetPhotoViewerPage({required this.storagePath, this.caption, this.entry, this.petName, super.key});

  /// Gallery entries can supply their real owner-scoped date and pet metadata.
  /// Other callers keep the existing immersive viewer.
  final PetPhotoEntry? entry;
  final String? petName;

  final String storagePath;

  /// "Passeggiata del ..." under the photo, when it was taken on a walk.
  final String? caption;

  @override
  State<PetPhotoViewerPage> createState() => _PetPhotoViewerPageState();
}

class _PetPhotoViewerPageState extends State<PetPhotoViewerPage> {
  late Future<Uint8List?> _bytes = PetPhotoRepository().loadBytes(widget.storagePath);

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.entry != null) return _detail(context);
    return Scaffold(
      backgroundColor: AppColors.mediaBackground,
      appBar: AppBar(
        backgroundColor: AppColors.mediaBackground,
        foregroundColor: AppColors.onMedia,
        // Black media surfaces need explicit ink instead of the page theme.
        iconTheme: const IconThemeData(color: AppColors.onMedia),
        actionsIconTheme: const IconThemeData(color: AppColors.onMedia),
        elevation: 0,
      ),
      body: FutureBuilder<Uint8List?>(
        future: _bytes,
        builder: (context, snapshot) {
          // The thumbnail (already here) until the whole photo is: no black page.
          final bytes =
              snapshot.data ?? PetPhotoRepository.thumbnailInMemory(widget.storagePath);
          if (bytes == null) {
            return const Center(
              child: PetLoader(color: AppColors.onMedia),
            );
          }
          final caption = widget.caption;
          return Column(
            children: [
              Expanded(
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: SizedBox.expand(
                    child: Image.memory(bytes, fit: BoxFit.contain, gaplessPlayback: true),
                  ),
                ),
              ),
              if (caption != null) _ViewerCaption(caption),
            ],
          );
        },
      ),
    );
  }

  Widget _detail(BuildContext context) {
    final date = widget.entry?.takenAt;
    final caption = widget.caption;
    final petName = widget.petName;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(title: date == null
          ? context.l10n.petsMediaGalleryTitle
          : formatAppDate(date.toLocal(), 'd MMMM y')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: LayoutBuilder(builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: SizedBox(
                  height: constraints.maxWidth * 1.12,
                  child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.large),
                  child: ColoredBox(
                    key: const ValueKey('photo-media-panel'),
                    color: AppColors.secondarySoft,
                    child: FutureBuilder<Uint8List?>(
                      future: _bytes,
                      builder: (context, snapshot) {
                        final bytes = snapshot.data ??
                            PetPhotoRepository.thumbnailInMemory(widget.storagePath);
                        if (bytes == null) {
                          if (snapshot.connectionState != ConnectionState.done) {
                            return const Center(child: PetLoader());
                          }
                          return Center(child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Text(context.l10n.petsMediaOperationFailed, textAlign: TextAlign.center),
                              TextButton(onPressed: () => setState(() {
                                _bytes = PetPhotoRepository().loadBytes(widget.storagePath);
                              }), child: Text(context.l10n.commonRetry)),
                            ]),
                          ));
                        }
                        return InteractiveViewer(
                          minScale: 1, maxScale: 4,
                          child: SizedBox.expand(
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: ColoredBox(
                                // Keep the readable backing behind the media
                                // itself, not across the whole letterbox.
                                // The surrounding panel uses the page's
                                // tonal surface; image bytes and zoom stay
                                // unchanged, with no cropping.
                                key: const ValueKey('photo-media-backing'),
                                color: AppColors.mediaDetailBacking,
                                child: Image.memory(bytes, gaplessPlayback: true),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.4),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (petName != null)
                        _PhotoMetadataCard(
                          icon: Icons.pets_rounded,
                          title: petName,
                          subtitle: date == null ? null : formatAppDate(date.toLocal(), 'HH:mm'),
                        ),
                      if (petName != null && caption != null)
                        const SizedBox(height: AppSpacing.xs),
                      if (caption != null)
                        _PhotoMetadataCard(
                          icon: Icons.directions_walk_rounded,
                          title: caption,
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton.icon(
                        key: const ValueKey('photo-return-gallery'),
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(context.l10n.petsMediaGalleryTitle),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          )),
        ),
      ),
    );
  }

}

/// Read-only, real photo metadata. No tap affordance for a walk unless a
/// destination is actually available; the single gallery action returns.
class _PhotoMetadataCard extends StatelessWidget {
  const _PhotoMetadataCard({required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    child: Row(children: [
      ExcludeSemantics(child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: AppColors.secondarySoft, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: AppColors.primary),
      )),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
        if (subtitle != null) Text(subtitle!, style: AppTextStyles.caption),
      ])),
    ]),
  );
}

/// Fullscreen video, streamed from a short-lived signed link (the bucket is
/// private) instead of being downloaded whole. Tap toggles play/pause.
class _VideoViewerPage extends StatefulWidget {
  const _VideoViewerPage({required this.storagePath, this.caption});

  final String storagePath;
  final String? caption;

  @override
  State<_VideoViewerPage> createState() => _VideoViewerPageState();
}

class _VideoViewerPageState extends State<_VideoViewerPage> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    _open();
  }

  Future<void> _open() async {
    final url = await PetPhotoRepository().signedVideoUrl(widget.storagePath);
    if (url == null) {
      if (mounted) setState(() => _failed = true);
      return;
    }
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    try {
      await controller.initialize();
    } catch (_) {
      await controller.dispose();
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) {
      await controller.dispose();
      return;
    }
    controller.addListener(_onTick);
    setState(() => _controller = controller);
    await controller.play();
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  void _togglePlay() {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else if (controller.value.position >= controller.value.duration) {
      controller.seekTo(Duration.zero).then((_) => controller.play());
    } else {
      controller.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: AppColors.mediaBackground,
      appBar: AppBar(
        backgroundColor: AppColors.mediaBackground,
        foregroundColor: AppColors.onMedia,
        // Black media surfaces need explicit ink instead of the page theme.
        iconTheme: const IconThemeData(color: AppColors.onMedia),
        actionsIconTheme: const IconThemeData(color: AppColors.onMedia),
        elevation: 0,
      ),
      body: _failed
          ? Center(
              child: Text(
                context.l10n.petsMediaVideoPlaybackFailed,
                style: const TextStyle(color: AppColors.onMedia),
              ),
            )
          : controller == null
              ? Center(child: PetLoader(label: context.l10n.petsMediaVideoLoading, color: AppColors.onMedia))
              : Column(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _togglePlay,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Center(
                              child: AspectRatio(
                                aspectRatio: controller.value.aspectRatio,
                                child: VideoPlayer(controller),
                              ),
                            ),
                            if (!controller.value.isPlaying)
                              const Icon(Icons.play_circle_fill_rounded, size: 72, color: AppColors.onMediaMuted),
                          ],
                        ),
                      ),
                    ),
                    if (widget.caption != null) _ViewerCaption(widget.caption!),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: VideoProgressIndicator(
                        controller,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: AppColors.onMedia,
                          bufferedColor: AppColors.onMediaSoft,
                          backgroundColor: AppColors.onMediaFaint,
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

/// The walk caption under a full-screen photo or video.
class _ViewerCaption extends StatelessWidget {
  const _ViewerCaption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.pets_rounded, size: 16, color: AppColors.onMediaMuted),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                text,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.onMedia),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
