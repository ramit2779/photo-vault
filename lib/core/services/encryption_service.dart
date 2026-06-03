import 'dart:io';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

// AES-256-GCM AEAD cipher. File format: [12-byte nonce][16-byte MAC][ciphertext]
class EncryptionService {
  static final _algorithm = AesGcm.with256bits();

  static Future<void> encryptFile(
    String sourcePath,
    String destPath,
    List<int> key,
  ) async {
    final src = File(sourcePath);
    if (!await src.exists()) {
      throw FileSystemException('Source file not found', sourcePath);
    }
    final plaintext = await src.readAsBytes();
    await encryptBytes(Uint8List.fromList(plaintext), destPath, key);
  }

  static Future<void> encryptBytes(
    Uint8List plaintext,
    String destPath,
    List<int> key,
  ) async {
    final secretKey = SecretKey(key);
    final box = await _algorithm.encrypt(plaintext, secretKey: secretKey);

    final out = BytesBuilder(copy: false);
    out.add(box.nonce);      // 12 bytes
    out.add(box.mac.bytes);  // 16 bytes
    out.add(box.cipherText);

    final dest = File(destPath);
    try {
      await dest.writeAsBytes(out.toBytes(), flush: true);
    } catch (e) {
      // Clean up partial write so callers don't see a corrupt file
      try {
        if (await dest.exists()) await dest.delete();
      } catch (_) {}
      rethrow;
    }
  }

  static Future<Uint8List> decryptFile(String encPath, List<int> key) async {
    final raw = await File(encPath).readAsBytes();
    if (raw.length < 28) throw const FormatException('file too short');

    final nonce = raw.sublist(0, 12);
    final mac   = Mac(raw.sublist(12, 28));
    final ct    = raw.sublist(28);

    final secretKey = SecretKey(key);
    final box = SecretBox(ct, nonce: nonce, mac: mac);
    final plain = await _algorithm.decrypt(box, secretKey: secretKey);
    return Uint8List.fromList(plain);
  }
}
