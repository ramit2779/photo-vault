import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/encryption_service.dart';
import '../../core/services/thumbnail_service.dart';
import '../entities/photo.dart';
import '../entities/vault.dart';
import '../repositories/photo_repository.dart';

// Top-level function for compute() — encrypts a source file on a background
// isolate. Passing only paths + key (not file bytes) keeps main-isolate memory
// flat regardless of source file size.
Future<void> _encryptFileTask(
    ({String src, String dest, List<int> key}) args) =>
    EncryptionService.encryptFile(args.src, args.dest, args.key);

class ImportPhotoUseCase {
  static const _uuid = Uuid();
  static const _videoExts = {'.mp4', '.mov', '.avi', '.mkv', '.webm', '.3gp', '.m4v'};

  final PhotoRepository _repo;
  final ThumbnailService _thumbnails;

  ImportPhotoUseCase(this._repo, this._thumbnails);

  Future<void> call(
    String sourcePath,
    VaultType vaultType,
    List<int> key, {
    String albumName = '',
  }) async {
    if (!await File(sourcePath).exists()) {
      throw FileSystemException('Source file not found', sourcePath);
    }

    final subDir = vaultType == VaultType.real ? 'real' : 'decoy';
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'vault_media', subDir));
    if (!await dir.exists()) await dir.create(recursive: true);

    final id = _uuid.v4();
    final encPath = p.join(dir.path, '$id.enc');
    final ext = p.extension(sourcePath).toLowerCase();
    final isVideo = _videoExts.contains(ext);

    String? thumbPath;
    try {
      // Run AES-256-GCM encryption on a background isolate so the UI thread
      // stays free during the CPU-intensive encrypt of large files.
      await compute(_encryptFileTask, (src: sourcePath, dest: encPath, key: key));
      final size = (await File(encPath).stat()).size;

      // Video: extract first frame via platform-native API (off main thread).
      // Image: decode/resize/encode on background isolate via compute().
      thumbPath = isVideo
          ? await _thumbnails.generateVideoThumbnail(
              sourcePath, dir.path, id, key)
          : await _thumbnails.generateEncryptedThumbnail(
              sourcePath, dir.path, id, key);
      final finalThumbPath = thumbPath ?? encPath;

      await _repo.add(Photo(
        id: id,
        encryptedPath: encPath,
        encryptedThumbnailPath: finalThumbPath,
        vaultType: vaultType,
        addedAt: DateTime.now(),
        fileSize: size,
        nonce: ext,
        albumName: albumName,
      ));
    } catch (e) {
      // Roll back: remove any encrypted artifacts so there are no orphaned files
      try {
        if (await File(encPath).exists()) await File(encPath).delete();
      } catch (_) {}
      if (thumbPath != null && thumbPath != encPath) {
        try {
          if (await File(thumbPath).exists()) await File(thumbPath).delete();
        } catch (_) {}
      }
      rethrow;
    }
  }
}
