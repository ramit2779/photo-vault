import '../entities/photo.dart';
import '../entities/vault.dart';

abstract class PhotoRepository {
  Future<List<Photo>> getByVault(VaultType vaultType);
  Future<List<Photo>> getByVaultPage(VaultType vaultType, int offset, int limit);
  Future<void> add(Photo photo);
  Future<void> update(Photo photo); // photo.id must be the Isar int-as-string from a prior read
  Future<void> delete(String id);
}
