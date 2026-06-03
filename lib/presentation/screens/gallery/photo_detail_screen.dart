import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../../../domain/entities/photo.dart';
import '../../../domain/entities/vault.dart';
import '../../providers/app_providers.dart';
import '../../providers/gallery_providers.dart';

// ─── Main screen ──────────────────────────────────────────────────────────────

class PhotoDetailScreen extends ConsumerStatefulWidget {
  final Photo photo;
  final List<Photo> photos;

  const PhotoDetailScreen({
    super.key,
    required this.photo,
    required this.photos,
  });

  @override
  ConsumerState<PhotoDetailScreen> createState() => _PhotoDetailScreenState();
}

class _PhotoDetailScreenState extends ConsumerState<PhotoDetailScreen> {
  late final PageController _pageController;
  late int _currentIndex;
  bool _showControls = true;
  Timer? _hideTimer;

  static const _videoExts = {'.mp4', '.mov', '.avi', '.mkv', '.webm', '.3gp', '.m4v'};

  static const _allowedExts = {
    '.jpg', '.jpeg', '.png', '.gif', '.webp', '.heic',
    '.mp4', '.mov', '.avi', '.mkv', '.webm', '.3gp', '.m4v',
  };

  static String _safeExt(String raw) {
    final lower = raw.toLowerCase();
    return _allowedExts.contains(lower) ? lower : '.bin';
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.photos.indexWhere((p) => p.id == widget.photo.id);
    if (_currentIndex < 0) _currentIndex = 0;
    _pageController = PageController(initialPage: _currentIndex);
    _startHideTimer();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _onTap() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  String _mimeType(String ext) {
    switch (ext.toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.webp':
        return 'image/webp';
      case '.heic':
        return 'image/heic';
      case '.mp4':
        return 'video/mp4';
      case '.mov':
        return 'video/quicktime';
      case '.avi':
        return 'video/x-msvideo';
      case '.mkv':
        return 'video/x-matroska';
      case '.webm':
        return 'video/webm';
      case '.3gp':
        return 'video/3gpp';
      case '.m4v':
        return 'video/x-m4v';
      default:
        return 'application/octet-stream';
    }
  }

  Future<void> _shareCurrentPhoto(Photo photo) async {
    final ext = _safeExt(photo.nonce.isEmpty ? '.jpg' : photo.nonce);
    final isVid = _videoExts.contains(ext);
    final tempDir = await getTemporaryDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;

    if (isVid) {
      final playerFile =
          await ref.read(videoTempFileProvider(photo.encryptedPath).future);
      if (playerFile == null || !mounted) return;
      final shareFile = File('${tempDir.path}/share_${ts}_vid$ext');
      await playerFile.copy(shareFile.path);
      try {
        await SharePlus.instance.share(
            ShareParams(files: [XFile(shareFile.path, mimeType: _mimeType(ext))]));
      } finally {
        try {
          await shareFile.delete();
        } catch (_) {}
      }
    } else {
      final bytes =
          await ref.read(decryptedFileBytesProvider(photo.encryptedPath).future);
      if (bytes == null || !mounted) return;
      final shareFile = File('${tempDir.path}/share_${ts}_img$ext');
      await shareFile.writeAsBytes(bytes, flush: true);
      try {
        await SharePlus.instance.share(
            ShareParams(files: [XFile(shareFile.path, mimeType: _mimeType(ext))]));
      } finally {
        try {
          await shareFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<void> _saveToDevice(Photo photo) async {
    final messenger = ScaffoldMessenger.of(context);
    final ext = _safeExt(photo.nonce.isEmpty ? '.jpg' : photo.nonce);
    final isVid = _videoExts.contains(ext);
    final tempDir = await getTemporaryDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;

    try {
      final hasAccess = await Gal.hasAccess(toAlbum: false);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: false);
        if (!granted) {
          if (mounted) {
            messenger.showSnackBar(const SnackBar(
              content: Text('Permission denied — cannot save to Photos'),
              backgroundColor: Color(0xFF2A2A2A),
              behavior: SnackBarBehavior.floating,
            ));
          }
          return;
        }
      }

      if (isVid) {
        final playerFile =
            await ref.read(videoTempFileProvider(photo.encryptedPath).future);
        if (playerFile == null || !mounted) return;
        final saveFile = File('${tempDir.path}/save_${ts}_vid$ext');
        await playerFile.copy(saveFile.path);
        try {
          await Gal.putVideo(saveFile.path);
        } finally {
          try { await saveFile.delete(); } catch (_) {}
        }
      } else {
        final bytes =
            await ref.read(decryptedFileBytesProvider(photo.encryptedPath).future);
        if (bytes == null || !mounted) return;
        final saveFile = File('${tempDir.path}/save_${ts}_img$ext');
        await saveFile.writeAsBytes(bytes, flush: true);
        try {
          await Gal.putImage(saveFile.path);
        } finally {
          try { await saveFile.delete(); } catch (_) {}
        }
      }

      if (mounted) {
        messenger.showSnackBar(const SnackBar(
          content: Text('Saved to Photos'),
          backgroundColor: Color(0xFF2A2A2A),
          behavior: SnackBarBehavior.floating,
        ));
      }
    } on GalException catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(
          content: Text('Could not save: ${e.type.message}'),
          backgroundColor: const Color(0xFF2A2A2A),
          behavior: SnackBarBehavior.floating,
        ));
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(const SnackBar(
          content: Text('Could not save to Photos'),
          backgroundColor: Color(0xFF2A2A2A),
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  Future<void> _moveToAlbum(Photo photo) async {
    final currentAlbum = photo.albumName;
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AlbumPickerSheet(currentAlbum: currentAlbum),
    );
    if (result == null || !mounted) return;

    String targetAlbum = result;
    if (result == '__new__') {
      final name = await _showAlbumNameDialog();
      if (name == null || name.trim().isEmpty || !mounted) return;
      targetAlbum = name.trim();
    }

    if (targetAlbum == currentAlbum) return;
    await ref.read(galleryProvider.notifier).moveToAlbum(photo, targetAlbum);
  }

  Future<String?> _showAlbumNameDialog() {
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
                borderSide: BorderSide(color: Colors.white24)),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white54)),
          ),
          onSubmitted: (_) => Navigator.pop(ctx, controller.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child:
                const Text('Create', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photos[_currentIndex];
    final isReal = ref.watch(vaultSessionProvider) == VaultType.real;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: _showControls
          ? AppBar(
              backgroundColor: Colors.black54,
              foregroundColor: Colors.white,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
              actions: [
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => _shareCurrentPhoto(photo),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  color: const Color(0xFF1E1E1E),
                  onSelected: (value) {
                    if (value == 'save') _saveToDevice(photo);
                    if (value == 'move') _moveToAlbum(photo);
                    if (value == 'delete') _confirmDelete(photo);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'save',
                      child: _MenuRow(
                        icon: Icons.save_alt_outlined,
                        label: 'Save to device',
                      ),
                    ),
                    if (isReal)
                      const PopupMenuItem(
                        value: 'move',
                        child: _MenuRow(
                          icon: Icons.drive_file_move_outlined,
                          label: 'Move to album',
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: _MenuRow(
                        icon: Icons.delete_outline,
                        label: 'Delete',
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ],
            )
          : null,
      body: GestureDetector(
        onTap: _onTap,
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) > 400) {
            Navigator.of(context).pop();
          }
        },
        child: PageView.builder(
          controller: _pageController,
          itemCount: widget.photos.length,
          onPageChanged: (i) => setState(() {
            _currentIndex = i;
            _showControls = true;
            _startHideTimer();
          }),
          itemBuilder: (context, index) {
            final p = widget.photos[index];
            final isVid = _videoExts.contains(p.nonce.toLowerCase());
            return Center(
              child: Hero(
                tag: index == _currentIndex
                    ? 'photo_${p.id}'
                    : 'photo_detail_${p.id}',
                child: isVid
                    ? _VideoContent(photo: p, showControls: _showControls)
                    : _ImageContent(photo: p),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Photo photo) async {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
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
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: const Text('Delete',
                    style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500)),
                onTap: () => Navigator.pop(context, true),
              ),
              ListTile(
                leading: const Icon(Icons.close, color: Colors.white54),
                title: const Text('Cancel',
                    style: TextStyle(color: Colors.white70)),
                onTap: () => Navigator.pop(context, false),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (confirm != true || !mounted) return;
    await ref.read(galleryProvider.notifier).deletePhoto(photo);
    if (widget.photos.length <= 1) {
      navigator.pop();
    } else {
      final newCount = widget.photos.length - 1;
      if (_currentIndex >= newCount) {
        setState(() => _currentIndex = newCount - 1);
      }
    }
  }
}

// ─── Popup menu row ───────────────────────────────────────────────────────────

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MenuRow({
    required this.icon,
    required this.label,
    this.color = Colors.white70,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color)),
        ],
      );
}

// ─── Album picker sheet ───────────────────────────────────────────────────────

class _AlbumPickerSheet extends ConsumerWidget {
  final String currentAlbum;
  const _AlbumPickerSheet({required this.currentAlbum});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(galleryProvider).valueOrNull ?? [];
    final albums = photos
        .map((p) => p.albumName)
        .where((a) => a.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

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
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Move to album',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16)),
              ),
            ),
            const Divider(color: Colors.white12, height: 1),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: Colors.white54),
              title: const Text('All Media',
                  style: TextStyle(color: Colors.white70)),
              trailing: currentAlbum.isEmpty
                  ? const Icon(Icons.check, color: Colors.white54, size: 18)
                  : null,
              onTap: () => Navigator.pop(context, ''),
            ),
            ...albums.map((a) => ListTile(
                  leading: const Icon(Icons.folder_outlined,
                      color: Colors.white54),
                  title:
                      Text(a, style: const TextStyle(color: Colors.white70)),
                  trailing: currentAlbum == a
                      ? const Icon(Icons.check,
                          color: Colors.white54, size: 18)
                      : null,
                  onTap: () => Navigator.pop(context, a),
                )),
            const Divider(color: Colors.white12, height: 1),
            ListTile(
              leading: const Icon(Icons.create_new_folder_outlined,
                  color: Colors.white54),
              title: const Text('New album…',
                  style: TextStyle(color: Colors.white70)),
              onTap: () => Navigator.pop(context, '__new__'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ─── Image display ────────────────────────────────────────────────────────────

class _ImageContent extends ConsumerWidget {
  final Photo photo;
  const _ImageContent({required this.photo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytesAsync = ref.watch(decryptedFileBytesProvider(photo.encryptedPath));

    return InteractiveViewer(
      minScale: 0.8,
      maxScale: 6.0,
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: bytesAsync.when(
            loading: () => const SizedBox(
              key: ValueKey('loading'),
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white38),
            ),
            error: (_, __) => const Icon(
              Icons.broken_image_outlined,
              key: ValueKey('error'),
              color: Colors.white24,
              size: 72,
            ),
            data: (bytes) => bytes == null
                ? const Icon(
                    Icons.lock_outline,
                    key: ValueKey('locked'),
                    color: Colors.white24,
                    size: 72,
                  )
                : Image.memory(
                    bytes,
                    key: ValueKey(photo.id),
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white24,
                        size: 72),
                  ),
          ),
        ),
      ),
    );
  }
}

// ─── Video display ────────────────────────────────────────────────────────────

class _VideoContent extends ConsumerWidget {
  final Photo photo;
  final bool showControls;
  const _VideoContent({required this.photo, required this.showControls});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fileAsync = ref.watch(videoTempFileProvider(photo.encryptedPath));

    return fileAsync.when(
      loading: () => const SizedBox(
        width: 48,
        height: 48,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white38),
      ),
      error: (_, __) =>
          const Icon(Icons.error_outline, color: Colors.white24, size: 72),
      data: (file) => file == null
          ? const Icon(Icons.lock_outline, color: Colors.white24, size: 72)
          : _VideoPlayer(file: file, showControls: showControls),
    );
  }
}

// ─── Video player ─────────────────────────────────────────────────────────────

class _VideoPlayer extends StatefulWidget {
  final File file;
  final bool showControls;
  const _VideoPlayer({required this.file, required this.showControls});

  @override
  State<_VideoPlayer> createState() => _VideoPlayerState();
}

class _VideoPlayerState extends State<_VideoPlayer> {
  late final VideoPlayerController _controller;
  bool _initialized = false;
  bool _wasPlayingBeforeScrub = false;
  bool _looping = true;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.file);
    _controller.initialize().then((_) {
      if (!mounted) return;
      _controller.setLooping(_looping);
      setState(() => _initialized = true);
      _controller.play();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleLoop() {
    setState(() => _looping = !_looping);
    _controller.setLooping(_looping);
  }

  void _openFullscreen() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        pageBuilder: (_, __, ___) =>
            _FullscreenVideoPage(controller: _controller),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 180),
      ),
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(
          child: SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: Colors.white38),
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(_controller),
          // Permanent subtle gradient at bottom for controls legibility
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 72,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
            ),
          ),
          // Center play/pause overlay
          if (widget.showControls)
            Center(
              child: ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: _controller,
                builder: (_, val, __) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: val.isPlaying ? _controller.pause : _controller.play,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      color: Colors.black38,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      val.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),
          // Bottom controls: seek + time + loop + fullscreen
          if (widget.showControls)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: _controller,
                builder: (_, value, __) {
                  final dur = value.duration;
                  final pos = value.position;
                  final progress = dur.inMilliseconds > 0
                      ? (pos.inMilliseconds / dur.inMilliseconds)
                          .clamp(0.0, 1.0)
                      : 0.0;

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 4, 2),
                    child: Row(
                      children: [
                        Text(_fmt(pos),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11)),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 2,
                              thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 5),
                              overlayShape: const RoundSliderOverlayShape(
                                  overlayRadius: 10),
                              activeTrackColor: Colors.white,
                              inactiveTrackColor: Colors.white38,
                              thumbColor: Colors.white,
                              overlayColor: Colors.white24,
                            ),
                            child: Slider(
                              value: progress,
                              onChangeStart: (_) {
                                _wasPlayingBeforeScrub =
                                    _controller.value.isPlaying;
                                _controller.pause();
                              },
                              onChanged: (v) => _controller.seekTo(Duration(
                                  milliseconds:
                                      (v * dur.inMilliseconds).round())),
                              onChangeEnd: (_) {
                                if (_wasPlayingBeforeScrub) _controller.play();
                              },
                            ),
                          ),
                        ),
                        Text(_fmt(dur),
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 11)),
                        GestureDetector(
                          onTap: _toggleLoop,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 6),
                            child: Icon(
                              Icons.loop,
                              color: _looping
                                  ? Colors.white
                                  : Colors.white38,
                              size: 18,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _openFullscreen,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 4, vertical: 6),
                            child: Icon(Icons.fullscreen,
                                color: Colors.white70, size: 20),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Fullscreen video page ────────────────────────────────────────────────────

class _FullscreenVideoPage extends StatefulWidget {
  final VideoPlayerController controller;
  const _FullscreenVideoPage({required this.controller});

  @override
  State<_FullscreenVideoPage> createState() => _FullscreenVideoPageState();
}

class _FullscreenVideoPageState extends State<_FullscreenVideoPage> {
  bool _showControls = true;
  Timer? _hideTimer;
  bool _wasPlayingBeforeScrub = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _startHideTimer();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _hideTimer?.cancel();
    super.dispose();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video centered with correct aspect ratio
            Center(
              child: AspectRatio(
                aspectRatio: widget.controller.value.aspectRatio,
                child: VideoPlayer(widget.controller),
              ),
            ),
            // Controls overlay — animated in/out
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !_showControls,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Top gradient
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 80,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black87, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                    // Bottom gradient
                    const Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 100,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black87, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                    // Top bar: exit fullscreen button
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.fullscreen_exit,
                                  color: Colors.white),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Center play/pause
                    Center(
                      child: ValueListenableBuilder<VideoPlayerValue>(
                        valueListenable: widget.controller,
                        builder: (_, val, __) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: val.isPlaying
                              ? widget.controller.pause
                              : widget.controller.play,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Colors.black45,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              val.isPlaying ? Icons.pause : Icons.play_arrow,
                              color: Colors.white,
                              size: 52,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Bottom seek bar
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        child: Padding(
                          padding:
                              const EdgeInsets.fromLTRB(12, 0, 12, 8),
                          child: ValueListenableBuilder<VideoPlayerValue>(
                            valueListenable: widget.controller,
                            builder: (_, value, __) {
                              final dur = value.duration;
                              final pos = value.position;
                              final progress = dur.inMilliseconds > 0
                                  ? (pos.inMilliseconds /
                                          dur.inMilliseconds)
                                      .clamp(0.0, 1.0)
                                  : 0.0;

                              return Row(
                                children: [
                                  Text(_fmt(pos),
                                      style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12)),
                                  Expanded(
                                    child: SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        trackHeight: 2,
                                        thumbShape:
                                            const RoundSliderThumbShape(
                                                enabledThumbRadius: 6),
                                        overlayShape:
                                            const RoundSliderOverlayShape(
                                                overlayRadius: 14),
                                        activeTrackColor: Colors.white,
                                        inactiveTrackColor: Colors.white38,
                                        thumbColor: Colors.white,
                                        overlayColor: Colors.white24,
                                      ),
                                      child: Slider(
                                        value: progress,
                                        onChangeStart: (_) {
                                          _wasPlayingBeforeScrub =
                                              widget.controller.value.isPlaying;
                                          widget.controller.pause();
                                        },
                                        onChanged: (v) =>
                                            widget.controller.seekTo(Duration(
                                                milliseconds: (v *
                                                        dur.inMilliseconds)
                                                    .round())),
                                        onChangeEnd: (_) {
                                          if (_wasPlayingBeforeScrub) {
                                            widget.controller.play();
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                  Text(_fmt(dur),
                                      style: const TextStyle(
                                          color: Colors.white54,
                                          fontSize: 12)),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
