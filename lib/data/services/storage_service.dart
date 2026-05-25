import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Tek ürün fotoğrafı yükle, download URL döndür
  Future<String> uploadProductImage({
    required String userId,
    required String productId,
    required File imageFile,
  }) async {
    final ext = path.extension(imageFile.path);
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}$ext';
    final ref = _storage
        .ref()
        .child('products')
        .child(userId)
        .child(productId)
        .child(fileName);

    final task = await ref.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await task.ref.getDownloadURL();
  }

  /// Birden fazla fotoğraf yükle (paralel)
  Future<List<String>> uploadProductImages({
    required String userId,
    required String productId,
    required List<File> imageFiles,
  }) async {
    final futures = imageFiles.map((file) => uploadProductImage(
          userId: userId,
          productId: productId,
          imageFile: file,
        ));
    return await Future.wait(futures);
  }

  /// Profil fotoğrafı yükle
  Future<String> uploadAvatar({
    required String userId,
    required File imageFile,
  }) async {
    final ref = _storage.ref().child('avatars').child('$userId.jpg');
    final task = await ref.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await task.ref.getDownloadURL();
  }
}
