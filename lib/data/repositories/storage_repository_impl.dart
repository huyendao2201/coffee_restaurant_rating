import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../domain/repositories/storage_repository.dart';
import '../../shared/exceptions/app_exception.dart';
import '../services/storage_service.dart';

/// Storage repository implementation
class StorageRepositoryImpl implements StorageRepository {
  final StorageService _storageService;

  StorageRepositoryImpl({required StorageService storageService})
      : _storageService = storageService;

  @override
  Future<Either<AppException, String>> uploadImage({
    required File file,
    required String path,
  }) async {
    try {
      final url = await _storageService.uploadImage(file: file, path: path);
      return Right(url);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(StorageException(
        message: 'Không thể tải ảnh lên',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, List<String>>> uploadImages({
    required List<File> files,
    required String path,
  }) async {
    try {
      final urls = await _storageService.uploadImages(files: files, path: path);
      return Right(urls);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(StorageException(
        message: 'Không thể tải ảnh lên',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> deleteImage(String url) async {
    try {
      await _storageService.deleteImage(url);
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(StorageException(
        message: 'Không thể xóa ảnh',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> deleteImages(List<String> urls) async {
    try {
      await _storageService.deleteImages(urls);
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(StorageException(
        message: 'Không thể xóa ảnh',
        originalError: e,
      ));
    }
  }
}
