import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/migration_service.dart';
import '../../../domain/entities/photo.dart';
import '../../../domain/entities/vault.dart';
import '../../providers/app_providers.dart';
import '../../providers/gallery_providers.dart';

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(vaultSessionProvider);
    final gallery = ref.watch(galleryProvider);
    final importProgress = ref.watch(importProgressProvider);
    final migrationState = ref.watch(migrationStateProvider);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Gallery', style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          // Albums only shown in real vault — decoy gallery has no albums concept
          if (session == VaultType.real)
            IconButton(
              icon: const Icon(Icons.photo_album_outlined),
              tooltip: 'Albums',
              onPressed: () => context.push('/gallery/albums'),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Migration banner
              gallery.maybeWhen(
                data: (photos) {
                  final needsMigration =
                      MigrationService.needsMigration(photos) ||
                          (migrationState?.running == true);
                  if (!needsMigration) return const SizedBox.shrink();
                  return _MigrationBanner(
                    state: migrationState,
                    onMigrate: migrationState?.running == true
                        ? null
                        : () => ref.read(galleryProvider.notifier).migrateAll(),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
              // Main gallery content
              Expanded(
                child: gallery.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white38),
                  ),
                  error: (_, __) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: Colors.white24),
                        const SizedBox(height: 12),
                        const Text('Failed to load',
                            style: TextStyle(color: Colors.white38)),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () => ref.invalidate(galleryProvider),
                          child: const Text('Retry',
                              style: TextStyle(color: Colors.white54)),
                        ),
                      ],
                    ),
                  ),
                  data: (photos) => photos.isEmpty
                      ? _EmptyState(
                          onAdd: () {
                            final m = ScaffoldMessenger.of(context);
                            ref
                                .read(galleryProvider.notifier)
                                .importFromPicker()
                                .then((f) => _showImportFailSnack(m, f));
                          },
                        )
                      : _PhotoGrid(photos: photos),
                ),
              ),
            ],
          ),
          // Import progress overlay
          if (importProgress != null)
            _ImportProgressOverlay(progress: importProgress),
        ],
      ),
      floatingActionButton: gallery.maybeWhen(
        data: (photos) => photos.isNotEmpty
            ? FloatingActionButton(
                onPressed: importProgress != null
                    ? null
                    : () {
                        final m = ScaffoldMessenger.of(context);
                        ref
                            .read(galleryProvider.notifier)
                            .importFromPicker()
                            .then((f) => _showImportFailSnack(m, f));
                      },
                backgroundColor: const Color(0xFF2A2A2A),
                foregroundColor: Colors.white,
                elevation: 4,
                child: const Icon(Icons.add),
              )
            : null,
        orElse: () => null,
      ),
    );
  }

  void _showImportFailSnack(ScaffoldMessengerState messenger, int failures) {
    if (failures <= 0) return;
    messenger.showSnackBar(SnackBar(
      content: Text(
          '$failures item${failures == 1 ? '' : 's'} could not be imported'),
      backgroundColor: const Color(0xFF2A2A2A),
      behavior: SnackBarBehavior.floating,
    ));
  }
}

// ─── Migration banner ─────────────────────────────────────────────────────────

class _MigrationBanner extends StatelessWidget {
  final ({int done, int total, bool running})? state;
  final VoidCallback? onMigrate;

  const _MigrationBanner({this.state, this.onMigrate});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final isRunning = s?.running == true;
    final progress = s != null && s.total > 0 ? s.done / s.total : 0.0;
    final current = s != null ? (s.done < s.total ? s.done + 1 : s.total) : 1;

    return Container(
      width: double.infinity,
      color: const Color(0xFF1A1200),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, color: Color(0xFFFFCC00), size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRunning
                      ? 'Encrypting $current of ${s!.total}…'
                      : 'Unencrypted photos found — tap to secure',
                  style: const TextStyle(
                      color: Color(0xFFFFCC00),
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                ),
                if (isRunning) ...[
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white12,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Color(0xFFFFCC00)),
                    minHeight: 2,
                  ),
                ],
              ],
            ),
          ),
          if (!isRunning)
            TextButton(
              onPressed: onMigrate,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFFFCC00),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Encrypt now', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

// ─── Import progress overlay ──────────────────────────────────────────────────

class _ImportProgressOverlay extends StatelessWidget {
  final ({int done, int total}) progress;
  const _ImportProgressOverlay({required this.progress});

  @override
  Widget build(BuildContext context) {
    final current =
        progress.done < progress.total ? progress.done + 1 : progress.total;
    return Positioned(
      bottom: 80,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 12)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white54),
                ),
                const SizedBox(width: 10),
                Text(
                  'Importing $current of ${progress.total}…',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress.total > 0 ? progress.done / progress.total : 0,
              backgroundColor: Colors.white12,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Colors.white38),
              minHeight: 2,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Photo grid ───────────────────────────────────────────────────────────────

class _PhotoGrid extends StatelessWidget {
  final List<Photo> photos;
  const _PhotoGrid({required this.photos});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cols = width > 900 ? 6 : width > 600 ? 4 : 3;
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      // Pre-load tiles 500px beyond the viewport to reduce pop-in while scrolling
      cacheExtent: 500.0,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: photos.length,
      itemBuilder: (context, index) {
        final photo = photos[index];
        return GalleryNotifier.isVideo(photo)
            ? _VideoTile(photo: photo, photos: photos, key: ValueKey(photo.id))
            : _PhotoTile(photo: photo, photos: photos, key: ValueKey(photo.id));
      },
    );
  }
}

// ─── Photo tile ───────────────────────────────────────────────────────────────

class _PhotoTile extends ConsumerWidget {
  final Photo photo;
  final List<Photo> photos;
  const _PhotoTile({required this.photo, required this.photos, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thumbPath = photo.encryptedThumbnailPath.isNotEmpty
        ? photo.encryptedThumbnailPath
        : photo.encryptedPath;

    final bytesAsync = ref.watch(decryptedFileBytesProvider(thumbPath));

    return GestureDetector(
      onTap: () => context.push('/gallery/photo',
          extra: (photo: photo, photos: photos)),
      onLongPress: () => _showDeleteDialog(context, ref),
      child: Hero(
        tag: 'photo_${photo.id}',
        child: Container(
          color: const Color(0xFF1A1A1A),
          child: bytesAsync.when(
            loading: () => const _ThumbnailSkeleton(),
            error: (_, __) => const _BrokenTile(),
            data: (bytes) => bytes == null
                ? const _BrokenTile()
                : _FadeImage(bytes: bytes),
          ),
        ),
      ),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        content: const Text(
          'Remove this item from your vault?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await ref.read(galleryProvider.notifier).deletePhoto(photo);
  }
}

// ─── Video tile ───────────────────────────────────────────────────────────────

class _VideoTile extends ConsumerWidget {
  final Photo photo;
  final List<Photo> photos;
  const _VideoTile({required this.photo, required this.photos, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A real thumbnail exists when it was generated separately from the full
    // encrypted file (videos imported before this version fall back to the
    // camera-icon placeholder so we never decrypt a 100MB video as a tile).
    final hasThumb = photo.encryptedThumbnailPath.isNotEmpty &&
        photo.encryptedThumbnailPath != photo.encryptedPath;

    return GestureDetector(
      onTap: () => context.push('/gallery/photo',
          extra: (photo: photo, photos: photos)),
      onLongPress: () => _showDeleteDialog(context, ref),
      child: Hero(
        tag: 'photo_${photo.id}',
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasThumb)
              _VideoThumb(thumbPath: photo.encryptedThumbnailPath)
            else
              Container(
                color: const Color(0xFF0A0A14),
                child: const Center(
                  child: Icon(Icons.videocam_outlined,
                      color: Colors.white12, size: 36),
                ),
              ),
            const Positioned(
              bottom: 4,
              right: 4,
              child: Icon(Icons.play_circle_outline,
                  color: Colors.white70, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        content: const Text(
          'Remove this item from your vault?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await ref.read(galleryProvider.notifier).deletePhoto(photo);
  }
}

// ─── Video thumbnail tile background ─────────────────────────────────────────

class _VideoThumb extends ConsumerWidget {
  final String thumbPath;
  const _VideoThumb({required this.thumbPath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytesAsync = ref.watch(decryptedFileBytesProvider(thumbPath));
    return bytesAsync.when(
      loading: () => const _ThumbnailSkeleton(),
      error: (_, __) => const ColoredBox(color: Color(0xFF0A0A14)),
      data: (bytes) => bytes == null
          ? const ColoredBox(color: Color(0xFF0A0A14))
          : Image.memory(
              bytes,
              fit: BoxFit.cover,
              cacheWidth: 300,
              gaplessPlayback: true,
              frameBuilder: (_, child, frame, sync) =>
                  sync || frame != null
                      ? child
                      : const _ThumbnailSkeleton(),
            ),
    );
  }
}

// ─── Shared tile widgets ──────────────────────────────────────────────────────

class _ThumbnailSkeleton extends StatelessWidget {
  const _ThumbnailSkeleton();
  @override
  Widget build(BuildContext context) =>
      const ColoredBox(color: Color(0xFF1E1E1E));
}

class _BrokenTile extends StatelessWidget {
  const _BrokenTile();
  @override
  Widget build(BuildContext context) => const Center(
        child: Icon(Icons.broken_image_outlined,
            color: Colors.white12, size: 28),
      );
}

class _FadeImage extends StatelessWidget {
  final Uint8List bytes;
  const _FadeImage({required this.bytes});

  @override
  Widget build(BuildContext context) => Image.memory(
        bytes,
        fit: BoxFit.cover,
        cacheWidth: 300,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
            wasSynchronouslyLoaded || frame != null
                ? child
                : const _ThumbnailSkeleton(),
      );
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.photo_library_outlined,
              size: 72, color: Colors.white12),
          const SizedBox(height: 20),
          const Text('Your gallery is empty',
              style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 8),
          const Text('Tap + to add photos or videos',
              style: TextStyle(color: Colors.white24, fontSize: 13)),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_photo_alternate_outlined,
                color: Colors.white54),
            label: const Text('Add media',
                style: TextStyle(color: Colors.white54)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white24),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
