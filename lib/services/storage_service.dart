import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../core/app_exception.dart';
import '../core/constants.dart';

/// Uploads report photos to Firebase Storage.
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads to reports/{uid}/{timestamp}.jpg and returns the download URL.
  /// storage.rules only allow a user to write inside their own {uid} folder,
  /// only images, and only under 5 MB.
  Future<String> uploadReportPhoto(String uid, File file) async {
    if (await file.length() > AppConstants.maxPhotoBytes) {
      throw const AppException('errPhotoTooBig');
    }
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref('reports/$uid/$fileName');
      await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw AppException(
          e.code == 'unauthorized' ? 'errPermission' : 'errServer');
    }
  }
}
