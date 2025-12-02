import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:uuid/uuid.dart';
import '../../shared/exceptions/app_exception.dart';

/// Service xử lý upload/delete ảnh lên Firebase Storage
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  /// Upload ảnh lên Firebase Storage
  /// [file] - File ảnh cần upload
  /// [path] - Đường dẫn lưu trữ (places, reviews, avatars)
  /// Returns URL của ảnh đã upload
  Future<String> uploadImage({
    required File file,
    required String path,
    int quality = 70,
    int maxWidth = 1080,
  }) async {
    try {
      // Compress image before upload
      final compressedFile = await _compressImage(
        file: file,
        quality: quality,
        maxWidth: maxWidth,
      );

      final fileName = '${_uuid.v4()}.jpg';
      final ref = _storage.ref().child(path).child(fileName);

      // Upload file
      final uploadTask = ref.putFile(
        compressedFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      // Wait for upload to complete
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      throw StorageException(message: 'Lỗi upload ảnh: ${e.message}');
    } catch (e) {
      throw StorageException(message: 'Lỗi upload ảnh: $e');
    }
  }

  /// Upload nhiều ảnh
  Future<List<String>> uploadImages({
    required List<File> files,
    required String path,
    int quality = 70,
    int maxWidth = 1080,
  }) async {
    final urls = <String>[];

    for (final file in files) {
      final url = await uploadImage(
        file: file,
        path: path,
        quality: quality,
        maxWidth: maxWidth,
      );
      urls.add(url);
    }

    return urls;
  }

  /// Xóa ảnh từ Firebase Storage
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } on FirebaseException catch (e) {
      throw StorageException(message: 'Lỗi xóa ảnh: ${e.message}');
    } catch (e) {
      throw StorageException(message: 'Lỗi xóa ảnh: $e');
    }
  }

  /// Xóa nhiều ảnh
  Future<void> deleteImages(List<String> imageUrls) async {
    for (final url in imageUrls) {
      await deleteImage(url);
    }
  }

  /// Compress ảnh trước khi upload
  Future<File> _compressImage({
    required File file,
    required int quality,
    required int maxWidth,
  }) async {
    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      '${file.path}_compressed.jpg',
      quality: quality,
      minWidth: maxWidth,
      minHeight: (maxWidth * 0.75).toInt(),
    );

    return result != null ? File(result.path) : file;
  }
}
