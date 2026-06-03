import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class MediaService {
  static const _uuid = Uuid();

  Future<Directory> _ensureDir(String subDir) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'vault_media', subDir));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<String> copyToVault(String sourcePath, String subDir) async {
    final dir = await _ensureDir(subDir);
    final ext = p.extension(sourcePath);
    final destPath = p.join(dir.path, '${_uuid.v4()}$ext');
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<int> getFileSize(String path) async {
    return (await File(path).stat()).size;
  }

  Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
