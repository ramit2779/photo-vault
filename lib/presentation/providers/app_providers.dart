import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/key_service.dart';
import '../../core/services/secure_storage_service.dart';
import '../../data/models/photo_model.dart';
import '../../data/repositories/photo_repository_impl.dart';
import '../../domain/entities/vault.dart';
import '../../domain/repositories/photo_repository.dart';
import '../../core/services/vault_session.dart';
import '../../domain/usecases/unlock_vault_usecase.dart';

export '../../core/services/vault_session.dart' show vaultSessionProvider, VaultSession;

final isarProvider = FutureProvider<Isar>((ref) async {
  final dir = await getApplicationDocumentsDirectory();
  return Isar.open(
    [PhotoModelSchema],
    directory: dir.path,
    name: AppConstants.isarDbName,
  );
});

final secureStorageProvider = Provider<SecureStorageService>(
  (_) => SecureStorageService(),
);

final keyServiceProvider = Provider<KeyService>(
  (ref) => KeyService(ref.watch(secureStorageProvider)),
);

final photoRepositoryProvider = FutureProvider<PhotoRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return PhotoRepositoryImpl(isar);
});

final unlockVaultProvider = Provider<UnlockVaultUseCase>(
  (ref) => UnlockVaultUseCase(ref.watch(secureStorageProvider)),
);

/// Loads the AES-256 vault key for the currently active vault from secure storage.
/// Returns null when the vault is locked or key has not been created yet.
final encryptionKeyProvider = FutureProvider<List<int>?>((ref) async {
  final vaultType = ref.watch(vaultSessionProvider);
  if (vaultType == null) return null;
  final keyService = ref.watch(keyServiceProvider);
  final storageKey = vaultType == VaultType.real
      ? AppConstants.vaultKeyReal
      : AppConstants.vaultKeyDecoy;
  return keyService.getVaultKey(storageKey);
});

/// True once the user has set the real vault PIN.
final hasPinsSetupProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  final pin = await storage.read(AppConstants.pinRealKey);
  return pin != null && pin.isNotEmpty;
});

/// Whether biometric unlock is enabled (defaults true if never set).
final biometricEnabledProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  final v = await storage.read(AppConstants.biometricEnabledKey);
  return v != 'false';
});
