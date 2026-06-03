import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/photo.dart';
import '../../providers/gallery_providers.dart';

class AlbumListScreen extends ConsumerWidget {
  const AlbumListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gallery = ref.watch(galleryProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Albums', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: gallery.when(
        loading: () => const Center(
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white38),
        ),
        error: (_, __) => const Center(
          child: Text('Failed to load', style: TextStyle(color: Colors.white38)),
        ),
        data: (photos) {
          final albums = _buildAlbums(photos);
          if (albums.isEmpty) {
            return _EmptyAlbumsState(onAdd: () => _createAlbum(context, ref));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),
            itemCount: albums.length,
            itemBuilder: (context, i) => _AlbumCard(album: albums[i]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createAlbum(context, ref),
        backgroundColor: const Color(0xFF2A2A2A),
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.create_new_folder_outlined),
      ),
    );
  }

  List<_AlbumInfo> _buildAlbums(List<Photo> photos) {
    if (photos.isEmpty) return [];

    final allAlbum = _AlbumInfo(
      name: '',
      displayName: 'All Media',
      count: photos.length,
      cover: photos.first,
    );

    final map = <String, List<Photo>>{};
    for (final p in photos) {
      if (p.albumName.isNotEmpty) {
        map.putIfAbsent(p.albumName, () => []).add(p);
      }
    }

    final named = map.entries
        .map((e) => _AlbumInfo(
              name: e.key,
              displayName: e.key,
              count: e.value.length,
              cover: e.value.first,
            ))
        .toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));

    return [allAlbum, ...named];
  }

  Future<void> _createAlbum(BuildContext context, WidgetRef ref) async {
    final name = await _showNameDialog(context);
    if (name == null || name.trim().isEmpty) return;
    if (!context.mounted) return;
    final failures = await ref
        .read(galleryProvider.notifier)
        .importFromPicker(albumName: name.trim());
    if (failures > 0 && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            '$failures item${failures == 1 ? '' : 's'} could not be imported'),
        backgroundColor: const Color(0xFF2A2A2A),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<String?> _showNameDialog(BuildContext context) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('New Album', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Album name',
            hintStyle: TextStyle(color: Colors.white38),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
          ),
          onSubmitted: (_) => Navigator.pop(ctx, controller.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Create', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────

class _AlbumInfo {
  final String name;
  final String displayName;
  final int count;
  final Photo cover;
  const _AlbumInfo({
    required this.name,
    required this.displayName,
    required this.count,
    required this.cover,
  });
}

// ─── Album card ───────────────────────────────────────────────────────────────

class _AlbumCard extends ConsumerWidget {
  final _AlbumInfo album;
  const _AlbumCard({required this.album});

  static const _videoExts = {'.mp4', '.mov', '.avi', '.mkv', '.webm', '.3gp', '.m4v'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = album.cover;
    final isVideo = _videoExts.contains(cover.nonce.toLowerCase());
    // Only use the thumbnail path when a real thumbnail was generated;
    // fall back to placeholder so we never decrypt a 100MB video as a cover.
    final hasThumb = cover.encryptedThumbnailPath.isNotEmpty &&
        cover.encryptedThumbnailPath != cover.encryptedPath;
    final thumbPath = hasThumb ? cover.encryptedThumbnailPath : null;

    return GestureDetector(
      onTap: () => context.push('/gallery/album', extra: album.name),
      onLongPress: album.name.isEmpty ? null : () => _onLongPress(context, ref),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _AlbumCover(
                    thumbPath: thumbPath,
                    showVideoPlaceholder: isVideo && !hasThumb,
                  ),
                  const Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 48,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Text(
                      '${album.count}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Text(
              album.displayName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onLongPress(BuildContext context, WidgetRef ref) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _AlbumOptionsSheet(albumName: album.displayName),
    );
    if (action == null || !context.mounted) return;

    if (action == 'rename') {
      final newName = await _showRenameDialog(context, album.displayName);
      if (newName == null || newName.trim().isEmpty) return;
      if (!context.mounted) return;
      await ref.read(galleryProvider.notifier).renameAlbum(album.name, newName.trim());
    } else if (action == 'remove') {
      await ref.read(galleryProvider.notifier).deleteAlbum(album.name, deletePhotos: false);
    } else if (action == 'delete') {
      if (!context.mounted) return;
      final confirm = await _showDeleteConfirm(context);
      if (confirm != true || !context.mounted) return;
      await ref.read(galleryProvider.notifier).deleteAlbum(album.name, deletePhotos: true);
    }
  }

  Future<String?> _showRenameDialog(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Rename Album', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintStyle: TextStyle(color: Colors.white38),
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white24)),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white54)),
          ),
          onSubmitted: (_) => Navigator.pop(ctx, controller.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Rename', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showDeleteConfirm(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Delete Album', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Delete this album and all its media? This cannot be undone.',
          style: TextStyle(color: Colors.white54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}

class _AlbumCover extends ConsumerWidget {
  // thumbPath is null only for videos that have no frame thumbnail yet
  // (imported before video_thumbnail was added). In that case showVideoPlaceholder
  // is true and we show a camera icon instead of attempting to decrypt.
  final String? thumbPath;
  final bool showVideoPlaceholder;
  const _AlbumCover({
    required this.thumbPath,
    this.showVideoPlaceholder = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (showVideoPlaceholder) {
      return Container(
        color: const Color(0xFF0A0A14),
        child: const Center(
          child: Icon(Icons.videocam_outlined, color: Colors.white24, size: 40),
        ),
      );
    }
    final path = thumbPath ?? '';
    final bytesAsync = ref.watch(decryptedFileBytesProvider(path));
    return bytesAsync.when(
      loading: () => const ColoredBox(color: Color(0xFF1E1E1E)),
      error: (_, __) => const ColoredBox(color: Color(0xFF1A1A1A)),
      data: (bytes) => bytes == null
          ? const ColoredBox(color: Color(0xFF1A1A1A))
          : Image.memory(
              bytes,
              fit: BoxFit.cover,
              cacheWidth: 300,
              gaplessPlayback: true,
              frameBuilder: (_, child, frame, sync) =>
                  sync || frame != null
                      ? child
                      : const ColoredBox(color: Color(0xFF1E1E1E)),
            ),
    );
  }
}

// ─── Album options sheet (long-press) ─────────────────────────────────────────

class _AlbumOptionsSheet extends StatelessWidget {
  final String albumName;
  const _AlbumOptionsSheet({required this.albumName});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(albumName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16)),
              ),
            ),
            const Divider(color: Colors.white12, height: 1),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: Colors.white70),
              title:
                  const Text('Rename', style: TextStyle(color: Colors.white70)),
              onTap: () => Navigator.pop(context, 'rename'),
            ),
            ListTile(
              leading:
                  const Icon(Icons.folder_off_outlined, color: Colors.white70),
              title: const Text('Remove album',
                  style: TextStyle(color: Colors.white70)),
              subtitle: const Text('Media stays in your vault',
                  style: TextStyle(color: Colors.white38, fontSize: 12)),
              onTap: () => Navigator.pop(context, 'remove'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined,
                  color: Colors.redAccent),
              title: const Text('Delete album + media',
                  style: TextStyle(color: Colors.redAccent)),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyAlbumsState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyAlbumsState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.photo_album_outlined, size: 64, color: Colors.white12),
          const SizedBox(height: 20),
          const Text('No albums yet',
              style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 8),
          const Text('Tap + to create your first album',
              style: TextStyle(color: Colors.white24, fontSize: 13)),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.create_new_folder_outlined,
                color: Colors.white54),
            label: const Text('New Album',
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
