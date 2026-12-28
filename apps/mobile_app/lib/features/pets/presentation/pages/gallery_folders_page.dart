import 'package:flutter/material.dart';

import '../../../../design_system/responsive.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../data/pet_demo_store.dart';
import '../../data/pet_photo_repository.dart';
import '../../domain/pet_models.dart';
import '../widgets/pet_avatar.dart';
import 'pet_gallery_page.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/app_card.dart';

/// Attività > Galleria: one folder per pet, two columns. The cover is the pet's
/// photo; a pet without photos is an invitation to add one.
class GalleryFoldersPage extends StatefulWidget {
  const GalleryFoldersPage({super.key, this.repository, this.photosLoader});

  /// Optional isolated repository and media reader, for native fixture tests.
  /// Production uses the existing owner-scoped repository on both routes.
  final PetPhotoRepository? repository;
  final Future<List<PetPhotoEntry>> Function(String)? photosLoader;

  @override
  State<GalleryFoldersPage> createState() => _GalleryFoldersPageState();
}

class _GalleryFoldersPageState extends State<GalleryFoldersPage> {
  late final Future<void> _ready = PetDemoStore.instance.ensureHydrated();

  /// The captions of every folder, read together once the pets are known.
  Future<Map<String, PetMediaCounts>>? _counts;

  @override
  void initState() {
    super.initState();
    PetDemoStore.changes.addListener(_petsChanged);
  }

  @override
  void dispose() {
    PetDemoStore.changes.removeListener(_petsChanged);
    super.dispose();
  }

  void _petsChanged() {
    if (mounted) setState(() => _counts = null);
  }

  Future<void> _open(PetProfile pet, {bool adding = false}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PetGalleryPage(
        pet: pet, startAdding: adding, photosLoader: widget.photosLoader)),
    );
    // Photos may have been added or removed there.
    if (mounted) setState(() => _counts = null);
  }

  /// Two, but one with a text so large that a word would break in half a screen.
  int _columns(BuildContext context) {
    final half = (MediaQuery.sizeOf(context).width - 2 * AppSpacing.page - AppSpacing.md) / 2;
    final word = MediaQuery.textScalerOf(context).scale(14) * 6;
    return word <= half - 2 * AppSpacing.md ? 2 : 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: context.l10n.petsMediaGalleryTitle, showBack: true),
      body: SafeArea(
        top: false,
        child: FutureBuilder<void>(
          future: _ready,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: PetLoader(label: context.l10n.petsMediaFoldersLoading));
            }
            final pets = PetDemoStore.instance.list();
            if (pets.isEmpty) {
              return CenteredPageState(
                child: EmptyState(text: context.l10n.petsMediaFoldersEmpty),
              );
            }
            // One request for all the folders, not one full list per pet.
            final counts = _counts ??=
                (widget.repository ?? PetPhotoRepository()).countsForPets([for (final pet in pets) pet.id]);
            final columns = _columns(context);
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.lg,
              ),
              itemCount: 1 + (pets.length / columns).ceil(),
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              // As tall as their texts need, the same in a row.
              itemBuilder: (context, index) {
                if (index == 0) return _GalleryOverview(pets: pets, counts: counts);
                final row = index - 1;
                return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    for (var i = row * columns; i < (row + 1) * columns; i++)
                      Expanded(
                        child: i < pets.length
                            ? _FolderCard(pet: pets[i], counts: counts, onOpen: _open)
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              );
              },
            );
          },
        ),
      ),
    );
  }
}

/// "12 foto", "12 foto · 2 video" or "1 video" for a folder's caption.
String galleryCountLabel(List<PetPhotoEntry> entries) {
  final videos = entries.where((entry) => entry.isVideo).length;
  return galleryCountLabelFor(PetMediaCounts(photos: entries.length - videos, videos: videos));
}

/// The same caption from counts already read (no list of entries needed).
String galleryCountLabelFor(PetMediaCounts counts) {
  final l10n = appL10n;
  final videos = counts.videos;
  final photos = counts.photos;
  if (videos == 0) return l10n.petsMediaCountPhotos(photos);
  if (photos == 0) return l10n.petsMediaCountVideos(videos);
  return l10n.petsMediaCountPhotosAndVideos(
    l10n.petsMediaCountPhotos(photos),
    l10n.petsMediaCountVideos(videos),
  );
}

/// Sum the same visible folder counts. A legacy stored profile photo counts
/// once when it is the only persisted photo, just as on its own folder.
PetMediaCounts galleryVisibleCounts(List<PetProfile> pets, Map<String, PetMediaCounts> counts) {
  var photos = 0;
  var videos = 0;
  for (final pet in pets) {
    final count = counts[pet.id] ?? const PetMediaCounts();
    photos += count.photos == 0 && count.videos == 0 && pet.photoPath != null ? 1 : count.photos;
    videos += count.videos;
  }
  return PetMediaCounts(photos: photos, videos: videos);
}

class _GalleryOverview extends StatelessWidget {
  const _GalleryOverview({required this.pets, required this.counts});
  final List<PetProfile> pets;
  final Future<Map<String, PetMediaCounts>> counts;

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, PetMediaCounts>>(
    future: counts,
    builder: (context, snapshot) {
      final all = snapshot.data;
      final total = all == null ? null : galleryVisibleCounts(pets, all);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (pets.length > 1 && total != null && total.photos + total.videos > 0) ...[
          AppCard(
            key: const ValueKey('gallery-folders-overview'),
            canvasStyle: CanvasCardStyle.mint,
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.l10n.settingsSectionPhotosVideos, style: AppTextStyles.title),
                const SizedBox(height: AppSpacing.xs),
                Text(galleryCountLabelFor(total), style: AppTextStyles.bodySmall),
              ])),
              const SizedBox(width: AppSpacing.sm),
              const CanvasArtwork(CanvasArt.gallery, size: 66),
            ]),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Semantics(header: true, child: Text(context.l10n.petsListTitle, style: AppTextStyles.title)),
      ]);
    },
  );
}

bool _hasFace(PetProfile pet) => pet.photoBytes != null || pet.photoPath != null;

class _FolderCard extends StatelessWidget {
  const _FolderCard({required this.pet, required this.counts, required this.onOpen});

  final PetProfile pet;
  final Future<Map<String, PetMediaCounts>> counts;
  final void Function(PetProfile pet, {bool adding}) onOpen;

  static const _coverHeight = 92.0;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, PetMediaCounts>>(
      future: counts,
      builder: (context, snapshot) {
        final all = snapshot.data;
        final read = all == null ? null : all[pet.id] ?? const PetMediaCounts();
        final none = read != null && read.photos == 0 && read.videos == 0;
        if (none && !_hasFace(pet)) return _invitation(context);
        return _folder(
          context,
          switch (read) {
            _ when snapshot.hasError => null,
            null => context.l10n.petsMediaFolderCounting,
            // The face saved before the gallery existed is the one photo in it.
            _ when none && pet.photoPath != null =>
              galleryCountLabelFor(const PetMediaCounts(photos: 1)),
            final counts => galleryCountLabelFor(counts),
          },
        );
      },
    );
  }

  Widget _folder(BuildContext context, String? caption) {
    final scale = appScaleOf(context);
    return AppCard(
      canvasStyle: CanvasCardStyle.mint,
      onTap: () => onOpen(pet),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: _coverHeight * scale, child: _cover()),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: _texts(
              caption == null ? null : Text(caption, style: AppTextStyles.caption),
              navigable: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cover() {
    final figure = ColoredBox(
      color: AppColors.secondarySoft,
      child: Center(child: PetRingAvatar(pet: pet.copyWith(clearPhoto: true), size: 72)),
    );
    if (pet.photoBytes case final bytes?) {
      return ColoredBox(color: AppColors.mediaThumbnailBacking,
        child: PetPhoto(key: ObjectKey(bytes), bytes: bytes, side: _coverHeight, fallback: figure));
    }
    if (pet.photoPath case final path?) {
      return ColoredBox(color: AppColors.mediaThumbnailBacking, child: StoredPetPhoto(
        key: ValueKey(path),
        path: path,
        side: _coverHeight,
        fallback: figure,
      ));
    }
    return figure;
  }

  Widget _invitation(BuildContext context) {
    final scale = appScaleOf(context);
    return AppCard(
      dashed: true,
      borderColor: AppColors.primary,
      onTap: () => onOpen(pet, adding: true),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: _coverHeight * scale,
            color: AppColors.primarySoft,
            alignment: Alignment.center,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: Icon(Icons.add_rounded, size: 28, color: AppColors.onPrimary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: _texts(
              Text(
                context.l10n.petsFormPhotoAdd,
                style: AppTextStyles.caption.copyWith(color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _texts(Widget? caption, {bool navigable = false}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(
              pet.name,
              style: AppTextStyles.title.copyWith(fontSize: 16),
            )),
            if (navigable) ...[
              const SizedBox(width: AppSpacing.xs),
              const ExcludeSemantics(child: Icon(
                Icons.chevron_right_rounded, size: 18, color: AppColors.primary,
              )),
            ],
          ]),
          if (caption != null) ...[const SizedBox(height: AppSpacing.xs), caption],
        ],
      );
}
