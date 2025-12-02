import 'package:dartz/dartz.dart';
import '../../shared/exceptions/app_exception.dart';
import '../entities/place_entity.dart';

/// Abstract favorite repository
abstract class FavoriteRepository {
  /// Get user's favorite places
  Future<Either<AppException, List<PlaceEntity>>> getFavorites(String userId);

  /// Check if place is favorited
  Future<Either<AppException, bool>> isFavorite(String userId, String placeId);

  /// Add place to favorites
  Future<Either<AppException, void>> addFavorite(String userId, String placeId);

  /// Remove place from favorites
  Future<Either<AppException, void>> removeFavorite(
    String userId,
    String placeId,
  );

  /// Toggle favorite status
  Future<Either<AppException, bool>> toggleFavorite(
    String userId,
    String placeId,
  );
}
