import 'package:isar/isar.dart';
import '../../domain/entities/photo.dart';
import '../../domain/entities/vault.dart';
import '../../domain/repositories/photo_repository.dart';
import '../models/photo_model.dart';

class PhotoRepositoryImpl implements PhotoRepository {
  final Isar _isar;
  PhotoRepositoryImpl(this._isar);

  @override
  Future<List<Photo>> getByVault(VaultType vaultType) async {
    final models = await _isar.photoModels
        .filter()
        .vaultTypeEqualTo(vaultType.index)
        .sortByAddedAtMsDesc()
        .findAll();
    return models.map(_toEntity).toList();
  }

  @override
  Future<List<Photo>> getByVaultPage(
      VaultType vaultType, int offset, int limit) async {
    final models = await _isar.photoModels
        .filter()
        .vaultTypeEqualTo(vaultType.index)
        .sortByAddedAtMsDesc()
        .offset(offset)
        .limit(limit)
        .findAll();
    return models.map(_toEntity).toList();
  }

  @override
  Future<void> add(Photo photo) async {
    await _isar.writeTxn(() async {
      await _isar.photoModels.put(_toModel(photo));
    });
  }

  @override
  Future<void> update(Photo photo) async {
    await _isar.writeTxn(() async {
      final model = _toModel(photo)..id = int.parse(photo.id);
      await _isar.photoModels.put(model);
    });
  }

  @override
  Future<void> delete(String id) async {
    await _isar.writeTxn(() async {
      await _isar.photoModels.delete(int.parse(id));
    });
  }

  Photo _toEntity(PhotoModel m) => Photo(
        id: m.id.toString(),
        encryptedPath: m.encryptedPath,
        encryptedThumbnailPath: m.encryptedThumbnailPath,
        vaultType: m.vaultType >= 0 && m.vaultType < VaultType.values.length
            ? VaultType.values[m.vaultType]
            : VaultType.real,
        addedAt: DateTime.fromMillisecondsSinceEpoch(m.addedAtMs),
        fileSize: m.fileSize,
        nonce: m.nonce,
        albumName: m.albumName,
      );

  PhotoModel _toModel(Photo p) => PhotoModel()
    ..encryptedPath = p.encryptedPath
    ..encryptedThumbnailPath = p.encryptedThumbnailPath
    ..vaultType = p.vaultType.index
    ..addedAtMs = p.addedAt.millisecondsSinceEpoch
    ..fileSize = p.fileSize
    ..nonce = p.nonce
    ..albumName = p.albumName;
}
