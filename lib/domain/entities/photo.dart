import 'package:equatable/equatable.dart';
import 'vault.dart';

class Photo extends Equatable {
  final String id;
  final String encryptedPath;
  final String encryptedThumbnailPath;
  final VaultType vaultType;
  final DateTime addedAt;
  final int fileSize;
  final String nonce;
  final String albumName; // '' = no album

  const Photo({
    required this.id,
    required this.encryptedPath,
    required this.encryptedThumbnailPath,
    required this.vaultType,
    required this.addedAt,
    required this.fileSize,
    required this.nonce,
    this.albumName = '',
  });

  Photo copyWith({String? albumName, String? encryptedThumbnailPath}) => Photo(
        id: id,
        encryptedPath: encryptedPath,
        encryptedThumbnailPath:
            encryptedThumbnailPath ?? this.encryptedThumbnailPath,
        vaultType: vaultType,
        addedAt: addedAt,
        fileSize: fileSize,
        nonce: nonce,
        albumName: albumName ?? this.albumName,
      );

  @override
  List<Object?> get props => [id, vaultType, addedAt];
}
