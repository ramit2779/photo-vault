import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/app_providers.dart';
import '../../providers/public_gallery_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _importing = false;

  Future<void> _openPrivate() async {
    final hasPins = await ref.read(hasPinsSetupProvider.future);
    if (!mounted) return;
    context.go(hasPins ? '/lock' : '/private/setup');
  }

  Future<void> _import() async {
    setState(() => _importing = true);
    try {
      final failures =
          await ref.read(publicGalleryProvider.notifier).importFromPicker();
      if (failures > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              '$failures item${failures == 1 ? '' : 's'} could not be imported'),
          backgroundColor: const Color(0xFF2A2A2A),
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pre-warm so the future resolves before the user taps the shield icon.
    ref.watch(hasPinsSetupProvider);
    final galleryAsync = ref.watch(publicGalleryProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Gallery',
            style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined, size: 20,
                color: Colors.white38),
            tooltip: 'Private',
            onPressed: _openPrivate,
          ),
        ],
      ),
      body: galleryAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
              strokeWidth: 2, color: Colors.white38),
        ),
        error: (_, __) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.white24),
              const SizedBox(height: 12),
              const Text('Could not load gallery',
                  style: TextStyle(color: Colors.white38)),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => ref.invalidate(publicGalleryProvider),
                child: const Text('Retry',
                    style: TextStyle(color: Colors.white54)),
              ),
            ],
          ),
        ),
        data: (files) => files.isEmpty
            ? _EmptyState(onImport: _import)
            : _PublicGrid(files: files),
      ),
      floatingActionButton: galleryAsync.maybeWhen(
        data: (files) => files.isNotEmpty
            ? FloatingActionButton(
                onPressed: _importing ? null : _import,
                backgroundColor: const Color(0xFF2A2A2A),
                foregroundColor: Colors.white,
                elevation: 4,
                child: _importing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white54),
                      )
                    : const Icon(Icons.add),
              )
            : null,
        orElse: () => null,
      ),
    );
  }
}

// ─── Grid ──────────────────────────────────────────────────────────────────────

class _PublicGrid extends ConsumerWidget {
  final List<File> files;
  const _PublicGrid({required this.files});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width;
    final cols = width > 900 ? 6 : width > 600 ? 4 : 3;

    return GridView.builder(
      padding: const EdgeInsets.all(2),
      cacheExtent: 500,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: files.length,
      itemBuilder: (context, i) => _PublicTile(file: files[i], files: files),
    );
  }
}

// ─── Tile ──────────────────────────────────────────────────────────────────────

class _PublicTile extends ConsumerWidget {
  final File file;
  final List<File> files;
  const _PublicTile({required this.file, required this.files});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isVideo = PublicGalleryNotifier.isVideo(file);

    return GestureDetector(
      onTap: () => _openViewer(context),
      onLongPress: () => _showDeleteDialog(context, ref),
      child: isVideo ? _VideoPlaceholder(file: file) : _ImageTile(file: file),
    );
  }

  void _openViewer(BuildContext context) {
    if (PublicGalleryNotifier.isVideo(file)) return; // video playback not in public gallery
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _PublicImageViewer(file: file),
    ));
  }

  Future<void> _showDeleteDialog(
      BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        content: const Text('Remove from gallery?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await ref.read(publicGalleryProvider.notifier).delete(file);
  }
}

// ─── Image tile ───────────────────────────────────────────────────────────────

class _ImageTile extends StatelessWidget {
  final File file;
  const _ImageTile({required this.file});

  @override
  Widget build(BuildContext context) => Image.file(
        file,
        fit: BoxFit.cover,
        cacheWidth: 300,
        frameBuilder: (_, child, frame, sync) =>
            sync || frame != null ? child : const _Skeleton(),
        errorBuilder: (_, __, ___) => const _BrokenTile(),
      );
}

// ─── Video placeholder tile ───────────────────────────────────────────────────

class _VideoPlaceholder extends StatelessWidget {
  final File file;
  const _VideoPlaceholder({required this.file});

  @override
  Widget build(BuildContext context) => const Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: Color(0xFF0A0A14)),
          Center(
            child: Icon(Icons.videocam_outlined,
                color: Colors.white12, size: 36),
          ),
          Positioned(
            bottom: 4,
            right: 4,
            child: Icon(Icons.play_circle_outline,
                color: Colors.white54, size: 18),
          ),
        ],
      );
}

// ─── Full-screen image viewer ──────────────────────────────────────────────────

class _PublicImageViewer extends StatelessWidget {
  final File file;
  const _PublicImageViewer({required this.file});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 6.0,
          child: Image.file(
            file,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.white24,
              size: 64,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onImport;
  const _EmptyState({required this.onImport});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.perm_media_outlined,
              size: 72, color: Colors.white12),
          const SizedBox(height: 20),
          const Text('Your gallery is empty',
              style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 8),
          const Text('Import photos and videos to get started',
              style: TextStyle(color: Colors.white24, fontSize: 13)),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: onImport,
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

// ─── Shared tile helpers ──────────────────────────────────────────────────────

class _Skeleton extends StatelessWidget {
  const _Skeleton();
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
