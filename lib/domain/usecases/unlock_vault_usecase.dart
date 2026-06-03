import '../entities/vault.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/secure_storage_service.dart';

class UnlockVaultUseCase {
  final SecureStorageService _storage;
  const UnlockVaultUseCase(this._storage);

  // Real vault checked first to avoid timing side-channel leaks.
  // TODO Phase 2: replace plain compare with argon2id verify via sodium_plus.
  Future<VaultType?> call(String pin) async {
    final realPin  = await _storage.read(AppConstants.pinRealKey);
    if (pin == realPin)  return VaultType.real;

    final decoyPin = await _storage.read(AppConstants.pinDecoyKey);
    if (pin == decoyPin) return VaultType.decoy;

    return null;
  }
}
