import 'package:isar/isar.dart';

part 'photo_model.g.dart';

@collection
class PhotoModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String encryptedPath;

  late String encryptedThumbnailPath;

  @Index()
  late int vaultType; // 0=decoy 1=real

  late int addedAtMs;
  late int fileSize;
  late String nonce;
  late String albumName; // '' = no album (shows in All Media)
}
