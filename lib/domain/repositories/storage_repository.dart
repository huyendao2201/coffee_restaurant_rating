import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../shared/exceptions/app_exception.dart';

/// Abstract storage repository
abstract class StorageRepository {
  /// Upload image and return URL
  Future<Either<AppException, String>> uploadImage({
    required File file,
    required String path,
  });

  /// Upload multiple images
  Future<Either<AppException, List<String>>> uploadImages({
    required List<File> files,
    required String path,
  });

  /// Delete image by URL
  Future<Either<AppException, void>> deleteImage(String url);

  /// Delete multiple images
  Future<Either<AppException, void>> deleteImages(List<String> urls);
}
