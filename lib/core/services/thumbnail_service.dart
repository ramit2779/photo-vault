import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:video_thumbnail/video_thumbnail.dart';
import 'encryption_service.dart';

// Top-level function — required by compute() (no closures, no instance capture).
// Decodes, resizes, and JPEG-encodes source image bytes on a background isolate
// so the UI thread is never blocked by CPU-intensive image processing.
Uint8List? _processImageBytes(Uint8List sourceBytes) {
  final decoded = img.decodeImage(sourceBytes);
  if (decoded == null) return null;

  const maxDim = 400;
  final img.Image resized;
  if (decoded.width <= maxDim && decoded.height <= maxDim) {
    resized = decoded;
  } else if (decoded.width >= decoded.height) {
    resized = img.copyResize(decoded,
        width: maxDim, interpolation: img.Interpolation.average);
  } else {
    resized = img.copyResize(decoded,
        height: maxDim, interpolation: img.Interpolation.average);
  }

  return Uint8List.fromList(img.encodeJpg(resized, quality: 72));
}

class ThumbnailService {
  static const maxDimension = 400;
  static const quality = 72;

  /// Generates an encrypted JPEG thumbnail from an image source file.
  /// Decode/resize/encode runs on a background isolate via compute() so that
  /// large images (4K+) do not block the UI thread during batch import.
  Future<String?> generateEncryptedThumbnail(
    String sourcePath,
    String destDir,
    String id,
    List<int> key,
  ) async {
    try {
      final sourceBytes = await File(sourcePath).readAsBytes();
      final jpeg = await compute(_processImageBytes, sourceBytes);
      if (jpeg == null) return null;

      final thumbPath = p.join(destDir, '${id}_thumb.enc');
      await EncryptionService.encryptBytes(jpeg, thumbPath, key);
      return thumbPath;
    } catch (_) {
      return null; // best-effort; caller falls back to full encrypted file
    }
  }

  /// Generates an encrypted JPEG thumbnail from the first frame of a video.
  /// Uses platform-native frame extraction via the video_thumbnail package
  /// (MediaMetadataRetriever on Android, AVAssetImageGenerator on iOS) —
  /// no heavy CPU work on the Dart/main isolate.
  Future<String?> generateVideoThumbnail(
    String sourcePath,
    String destDir,
    String id,
    List<int> key,
  ) async {
    try {
      final bytes = await VideoThumbnail.thumbnailData(
        video: sourcePath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: maxDimension,
        quality: quality,
      );
      if (bytes == null) return null;

      final thumbPath = p.join(destDir, '${id}_thumb.enc');
      await EncryptionService.encryptBytes(bytes, thumbPath, key);
      return thumbPath;
    } catch (_) {
      return null; // best-effort; caller falls back to full encrypted file
    }
  }
}
