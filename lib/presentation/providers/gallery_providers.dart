import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/encryption_service.dart';
import '../../core/services/media_service.dart';
import '../../core/services/migration_service.dart';
import '../../core/services/thumbnail_service.dart';
import '../../domain/entities/photo.dart';
import '../../domain/entities/vault.dart';
import '../../domain/usecases/import_photo_usecase.dart';
import 'app_providers.dart';

// ─── Service providers ───────────────────────────────────────────────────────

final mediaServiceProvider = Provider<MediaService>((_) => MediaService());

final thumbnailServiceProvider = Provider<ThumbnailService>((_) => ThumbnailService());

final importPhotoUseCaseProvider = FutureProvider<ImportPhotoUseCase>((ref) async {
  final repo = await ref.watch(photoRepositoryProvider.future);
  final thumbnails = ref.watch(thumbnailServiceProvider);
  return ImportPhotoUseCase(repo, thumbnails);
});

// ─── Import progress ─────────────────────────────────────────────────────────

/// ({done, total}) while importing; null when idle.
final importProgressProvider =
    StateProvider<({int done, int total})?>((_) => null);

// ─── Migration state ──────────────────────────────────────────────────────────

/// ({done, total, running}) while migration is in progress or pending; null when none.
final migrationStateProvider =
    StateProvider<({int done, int total, bool running})?>((_) => null);

// ─── Decrypt providers ────────────────────────────────────────────────────────

/// Decrypts an encrypted vault file. Keyed by path.
/// After successful load, keepAlive keeps bytes in memory for the session.
/// The keepAlive link is closed on vault lock to evict plaintext from memory.
final decryptedFileBytesProvider =
    FutureProvider.family.autoDispose<Uint8List?, String>(
  (ref, encPath) async {
    final key = await ref.watch(encryptionKeyProvider.future);
    if (key == null) return null;
    try {
      final bytes = await EncryptionService.decryptFile(encPath, key);
      final link = ref.keepAlive();
      // Evict cached plaintext immediately when the vault is locked
      ref.listen(vaultSessionProvider, (_, next) {
        if (next == null) link.close();
      });
      return bytes;
    } catch (_) {
      return null; // legacy plaintext or corrupt file — shown as broken tile
    }
  },
);

/// Decrypts a video file to a temp file for VideoPlayer.
/// Temp file is deleted when the provider is disposed (user navigates away or vault locks).
final videoTempFileProvider =
    FutureProvider.family.autoDispose<File?, String>(
  (ref, encPath) async {
    final key = await ref.watch(encryptionKeyProvider.future);
    if (key == null) return null;
    final bytes = await EncryptionService.decryptFile(encPath, key);
    final tempDir = await getTemporaryDirectory();
    final tmp = File(
        '${tempDir.path}/vault_vid_${const Uuid().v4()}.tmp');
    // Register cleanup BEFORE writing so a write failure still triggers deletion
    ref.onDispose(() async {
      try { await tmp.delete(); } catch (_) {}
    });
    await tmp.writeAsBytes(bytes, flush: true);
    return tmp;
  },
);

// ─── Gallery notifier ─────────────────────────────────────────────────────────

final galleryProvider =
    AsyncNotifierProvider.autoDispose<GalleryNotifier, List<Photo>>(
  GalleryNotifier.new,
);

class GalleryNotifier extends AutoDisposeAsyncNotifier<List<Photo>> {
  static const _videoExts = {'.mp4', '.mov', '.avi', '.mkv', '.webm', '.3gp', '.m4v'};
  static const _pageSize = 200;

  bool _videoThumbMigrationStarted = false;

  @override
  Future<List<Photo>> build() async {
    final vaultType = ref.watch(vaultSessionProvider);
    if (vaultType == null) return [];
    final repo = await ref.watch(photoRepositoryProvider.future);

    // Load first page immediately so the gallery renders without waiting
    // for the full collection (critical for vaults with 500+ items).
    final firstPage = await repo.getByVaultPage(vaultType, 0, _pageSize);

    if (firstPage.length == _pageSize) {
      // Vault likely has more items — background-load remaining pages.
      Future(() => _loadRemainingPages(vaultType, firstPage));
    } else {
      // All items fit in one page — check migration now.
      _triggerVideoThumbMigrationIfNeeded(firstPage);
    }

    return firstPage;
  }

  /// Fetches pages beyond the first in the background, appending each to state
  /// so the gallery grows incrementally rather than waiting for a full load.
  Future<void> _loadRemainingPages(
      VaultType vaultType, List<Photo> initial) async {
    final repo = await ref.read(photoRepositoryProvider.future);
    var offset = _pageSize;
    var accumulated = List<Photo>.from(initial);

    while (true) {
      List<Photo> page;
      try {
        page = await repo.getByVaultPage(vaultType, offset, _pageSize);
      } catch (_) {
        break;
      }
      if (page.isEmpty) break;

      accumulated = [...accumulated, ...page];
      offset += _pageSize;
      state = AsyncData(accumulated);

      if (page.length < _pageSize) break;
    }

    _triggerVideoThumbMigrationIfNeeded(accumulated);
  }

  void _triggerVideoThumbMigrationIfNeeded(List<Photo> photos) {
    if (!_videoThumbMigrationStarted &&
        MigrationService.needsVideoThumbnailMigration(photos)) {
      _videoThumbMigrationStarted = true;
      Future(() => migrateVideoThumbnails());
    }
  }

  /// Returns the number of files that failed to import (0 = all succeeded).
  Future<int> importFromPicker({String albumName = ''}) async {
    final picker = ImagePicker();
    final files = await picker.pickMultipleMedia();
    if (files.isEmpty) return 0;

    final vaultType = ref.read(vaultSessionProvider);
    if (vaultType == null) return 0;

    final key = await ref.read(encryptionKeyProvider.future);
    if (key == null) return 0;

    final useCase = await ref.read(importPhotoUseCaseProvider.future);
    ref.read(importProgressProvider.notifier).state = (done: 0, total: files.length);

    int failures = 0;
    try {
      for (var i = 0; i < files.length; i++) {
        try {
          await useCase(files[i].path, vaultType, key, albumName: albumName);
        } catch (_) {
          failures++;
        }
        ref.read(importProgressProvider.notifier).state =
            (done: i + 1, total: files.length);
      }
    } finally {
      ref.read(importProgressProvider.notifier).state = null;
    }

    ref.invalidateSelf();
    return failures;
  }

  Future<void> deletePhoto(Photo photo) async {
    final repo = await ref.read(photoRepositoryProvider.future);
    final media = ref.read(mediaServiceProvider);

    await repo.delete(photo.id);
    await media.deleteFile(photo.encryptedPath);
    if (photo.encryptedThumbnailPath.isNotEmpty &&
        photo.encryptedThumbnailPath != photo.encryptedPath) {
      await media.deleteFile(photo.encryptedThumbnailPath);
    }

    ref.invalidateSelf();
  }

  Future<void> migrateAll() async {
    final photos = state.valueOrNull ?? [];
    final pending = MigrationService.pendingPhotos(photos);
    if (pending.isEmpty) return;

    final key = await ref.read(encryptionKeyProvider.future);
    if (key == null) return;

    final repo = await ref.read(photoRepositoryProvider.future);
    final thumbnails = ref.read(thumbnailServiceProvider);
    final svc = MigrationService(repo, thumbnails);

    ref.read(migrationStateProvider.notifier).state =
        (done: 0, total: pending.length, running: true);

    await svc.migrateAll(photos, key, (done, total) {
      ref.read(migrationStateProvider.notifier).state =
          (done: done, total: total, running: done < total);
    });

    ref.read(migrationStateProvider.notifier).state = null;
    ref.invalidateSelf();
  }

  Future<void> migrateVideoThumbnails() async {
    final photos = state.valueOrNull ?? [];
    final pending = MigrationService.pendingVideoThumbnailPhotos(photos);
    if (pending.isEmpty) return;

    final key = await ref.read(encryptionKeyProvider.future);
    if (key == null) return;

    final repo = await ref.read(photoRepositoryProvider.future);
    final thumbnails = ref.read(thumbnailServiceProvider);
    final svc = MigrationService(repo, thumbnails);

    await svc.migrateVideoThumbnails(photos, key, (_, __) {});
    ref.invalidateSelf();
  }

  Future<void> moveToAlbum(Photo photo, String albumName) async {
    final repo = await ref.read(photoRepositoryProvider.future);
    await repo.update(photo.copyWith(albumName: albumName));
    ref.invalidateSelf();
  }

  Future<void> renameAlbum(String oldName, String newName) async {
    final photos = state.valueOrNull ?? [];
    final toUpdate = photos.where((p) => p.albumName == oldName).toList();
    if (toUpdate.isEmpty) return;
    final repo = await ref.read(photoRepositoryProvider.future);
    for (final p in toUpdate) {
      await repo.update(p.copyWith(albumName: newName));
    }
    ref.invalidateSelf();
  }

  // deletePhotos=false moves photos to All Media; true permanently deletes them
  Future<void> deleteAlbum(String albumName, {bool deletePhotos = false}) async {
    if (deletePhotos) {
      final toDelete = (state.valueOrNull ?? [])
          .where((p) => p.albumName == albumName)
          .toList();
      for (final p in toDelete) {
        await deletePhoto(p);
      }
    } else {
      await renameAlbum(albumName, '');
    }
  }

  static bool isVideo(Photo photo) =>
      _videoExts.contains(photo.nonce.toLowerCase());
}
