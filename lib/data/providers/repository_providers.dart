import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/place_repository.dart';
import '../../domain/repositories/review_repository.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../../domain/repositories/storage_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/repositories/report_repository.dart';
import '../repositories/auth_repository_impl.dart';
import '../repositories/place_repository_impl.dart';
import '../repositories/review_repository_impl.dart';
import '../repositories/favorite_repository_impl.dart';
import '../repositories/storage_repository_impl.dart';
import '../repositories/user_repository_impl.dart';
import '../repositories/report_repository_impl.dart';
import 'service_providers.dart';

/// Auth Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    authService: ref.watch(firebaseAuthServiceProvider),
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

/// Place Repository Provider
final placeRepositoryProvider = Provider<PlaceRepository>((ref) {
  return PlaceRepositoryImpl(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

/// Review Repository Provider
final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepositoryImpl(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

/// Favorite Repository Provider
final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  return FavoriteRepositoryImpl(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

/// Storage Repository Provider
final storageRepositoryProvider = Provider<StorageRepository>((ref) {
  return StorageRepositoryImpl(
    storageService: ref.watch(storageServiceProvider),
  );
});

/// User Repository Provider
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

/// Report Repository Provider
final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepositoryImpl(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});
