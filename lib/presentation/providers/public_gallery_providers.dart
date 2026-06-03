import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final publicGalleryProvider =
    AsyncNotifierProvider<PublicGalleryNotifier, List<File>>(
  PublicGalleryNotifier.new,
);

class PublicGalleryNotifier extends AsyncNotifier<List<File>> {
  static const _imageExts = {
    '.jpg', '.jpeg', '.png', '.gif', '.webp', '.heic', '.bmp',
  };
  static const _videoExts = {
    '.mp4', '.mov', '.avi', '.mkv', '.m4v', '.3gp', '.webm',
  };
  static final _mediaExts = {..._imageExts, ..._videoExts};

  static bool isVideo(File file) =>
      _videoExts.contains(p.extension(file.path).toLowerCase());

  Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'gallery'));
    await dir.create(recursive: true);
    return dir;
  }

  @override
  Future<List<File>> build() async {
    final dir = await _dir();
    // Snapshot the list before sorting to avoid partial-write race with imports.
    final entities = await dir.list().toList();
    final files = entities
        .whereType<File>()
        .where((f) {
          final ext = p.extension(f.path).toLowerCase();
          // Exclude in-progress temp files.
          return ext != '.tmp' && _mediaExts.contains(ext);
        })
        .toList()
      ..sort((a, b) =>
          b.statSync().modified.compareTo(a.statSync().modified));
    return files;
  }

  /// Copies picked media into the public gallery directory.
  /// Writes to a `.tmp` first then renames to avoid partial reads during listing.
  /// Returns the number of files that failed to copy.
  Future<int> importFromPicker() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultipleMedia();
    if (picked.isEmpty) return 0;

    final dir = await _dir();
    int failures = 0;

    for (final xf in picked) {
      final ext = p.extension(xf.path);
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final tmp = File(p.join(dir.path, '$stamp.tmp'));
      final dest = File(p.join(dir.path, '$stamp$ext'));
      try {
        await File(xf.path).copy(tmp.path);
        await tmp.rename(dest.path);
      } catch (_) {
        try { await tmp.delete(); } catch (_) {}
        failures++;
      }
    }

    ref.invalidateSelf();
    return failures;
  }

  Future<void> delete(File file) async {
    try { await file.delete(); } catch (_) {}
    ref.invalidateSelf();
  }
}
