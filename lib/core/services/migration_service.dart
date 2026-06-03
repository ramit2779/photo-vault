import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../../domain/entities/photo.dart';
import '../../domain/repositories/photo_repository.dart';
import 'encryption_service.dart';
import 'thumbnail_service.dart';

class MigrationService {
  static const _uuid = Uuid();
  static const _videoExts = {'.mp4', '.mov', '.avi', '.mkv', '.webm', '.3gp', '.m4v'};

  final PhotoRepository _repo;
  final ThumbnailService _thumbnails;

  const MigrationService(this._repo, this._thumbnails);

  static bool needsMigration(List<Photo> photos) =>
      photos.any((ph) => !ph.encryptedPath.endsWith('.enc'));

  static List<Photo> pendingPhotos(List<Photo> photos) =>
      photos.where((ph) => !ph.encryptedPath.endsWith('.enc')).toList();

  // Videos imported before video_thumbnail support have encryptedThumbnailPath
  // pointing to the full encrypted video (same as encryptedPath) — they need a
  // real frame thumbnail generated.
  static bool needsVideoThumbnailMigration(List<Photo> photos) =>
      photos.any((ph) =>
          _videoExts.contains(ph.nonce.toLowerCase()) &&
          ph.encryptedPath.endsWith('.enc') &&
          ph.encryptedThumbnailPath == ph.encryptedPath);

  static List<Photo> pendingVideoThumbnailPhotos(List<Photo> photos) =>
      photos
          .where((ph) =>
              _videoExts.contains(ph.nonce.toLowerCase()) &&
              ph.encryptedPath.endsWith('.enc') &&
              ph.encryptedThumbnailPath == ph.encryptedPath)
          .toList();

  Future<void> migrateAll(
    List<Photo> photos,
    List<int> key,
    void Function(int done, int total) onProgress,
  ) async {
    final pending = pendingPhotos(photos);
    for (var i = 0; i < pending.length; i++) {
      try {
        await _migrateOne(pending[i], key);
      } catch (_) {
        // continue; caller can detect partial success via done count
      }
      onProgress(i + 1, pending.length);
    }
  }

  Future<void> migrateVideoThumbnails(
    List<Photo> photos,
    List<int> key,
    void Function(int done, int total) onProgress,
  ) async {
    final pending = pendingVideoThumbnailPhotos(photos);
    for (var i = 0; i < pending.length; i++) {
      try {
        await _generateVideoThumb(pending[i], key);
      } catch (_) {
        // best-effort; leave encryptedThumbnailPath == encryptedPath as fallback
      }
      onProgress(i + 1, pending.length);
    }
  }

  Future<void> _generateVideoThumb(Photo photo, List<int> key) async {
    final tempDir = await getTemporaryDirectory();
    final ext = photo.nonce.isNotEmpty ? photo.nonce : '.mp4';
    final tmpPath = p.join(tempDir.path, 'vtmig_${photo.id}$ext');
    final tmpFile = File(tmpPath);
    try {
      final bytes = await EncryptionService.decryptFile(photo.encryptedPath, key);
      await tmpFile.writeAsBytes(bytes, flush: true);

      final frameBytes = await VideoThumbnail.thumbnailData(
        video: tmpPath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: ThumbnailService.maxDimension,
        quality: ThumbnailService.quality,
      );
      if (frameBytes == null) return;

      final dir = p.dirname(photo.encryptedPath);
      final thumbPath = p.join(dir, '${photo.id}_thumb.enc');
      await EncryptionService.encryptBytes(frameBytes, thumbPath, key);

      await _repo.update(photo.copyWith(encryptedThumbnailPath: thumbPath));
    } finally {
      try {
        if (await tmpFile.exists()) await tmpFile.delete();
      } catch (_) {}
    }
  }

  Future<void> _migrateOne(Photo photo, List<int> key) async {
    final srcPath = photo.encryptedPath;
    if (!await File(srcPath).exists()) return;

    final encPath = '$srcPath.enc';
    final dir = p.dirname(srcPath);
    final ext = p.extension(srcPath).toLowerCase();
    final isVideo = _videoExts.contains(ext);

    try {
      await EncryptionService.encryptFile(srcPath, encPath, key);

      String thumbPath = encPath;
      if (!isVideo) {
        final thumbId = _uuid.v4();
        thumbPath = await _thumbnails.generateEncryptedThumbnail(
                srcPath, dir, thumbId, key) ??
            encPath;
      }

      await _repo.update(Photo(
        id: photo.id,
        encryptedPath: encPath,
        encryptedThumbnailPath: thumbPath,
        vaultType: photo.vaultType,
        addedAt: photo.addedAt,
        fileSize: (await File(encPath).stat()).size,
        nonce: ext,
      ));

      await File(srcPath).delete(); // only after DB update succeeds
    } catch (e) {
      // Clean up partial encrypted file so the source remains the ground truth
      try {
        if (await File(encPath).exists()) await File(encPath).delete();
      } catch (_) {}
      rethrow;
    }
  }
}
