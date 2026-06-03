import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'secure_storage_service.dart';

class KeyService {
  final SecureStorageService _storage;
  const KeyService(this._storage);

  Future<List<int>> getOrCreateVaultKey(String storageKey) async {
    final existing = await _storage.read(storageKey);
    if (existing != null) return base64.decode(existing);
    final key = _generateKey();
    await _storage.write(storageKey, base64.encode(key));
    return key;
  }

  Future<List<int>?> getVaultKey(String storageKey) async {
    final stored = await _storage.read(storageKey);
    if (stored == null) return null;
    return base64.decode(stored);
  }

  Future<void> deleteVaultKey(String storageKey) => _storage.delete(storageKey);

  static Uint8List _generateKey() {
    final rng = Random.secure();
    return Uint8List.fromList(List.generate(32, (_) => rng.nextInt(256)));
  }
}
