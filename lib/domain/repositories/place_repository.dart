import 'package:dartz/dartz.dart';
import '../../shared/exceptions/app_exception.dart';
import '../../shared/enums/place_category.dart';
import '../entities/place_entity.dart';

/// Abstract place repository
abstract class PlaceRepository {
  /// Get all places with pagination
  Future<Either<AppException, List<PlaceEntity>>> getPlaces({
    int limit = 20,
    String? lastDocId,
    PlaceCategory? category,
    bool? isApproved,
  });

  /// Get place by ID
  Future<Either<AppException, PlaceEntity>> getPlaceById(String id);

  /// Get places by owner ID
  Future<Either<AppException, List<PlaceEntity>>> getPlacesByOwner(
    String ownerId,
  );

  /// Search places by name
  Future<Either<AppException, List<PlaceEntity>>> searchPlaces(
    String query, {
    PlaceCategory? category,
    int limit = 20,
  });

  /// Get nearby places
  Future<Either<AppException, List<PlaceEntity>>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    double radiusInKm = 5,
  });

  /// Create new place
  Future<Either<AppException, PlaceEntity>> createPlace(PlaceEntity place);

  /// Update place
  Future<Either<AppException, PlaceEntity>> updatePlace(PlaceEntity place);

  /// Delete place
  Future<Either<AppException, void>> deletePlace(String id);

  /// Approve place (admin only)
  Future<Either<AppException, void>> approvePlace(String id);

  /// Unapprove place (admin only)
  Future<Either<AppException, void>> unapprovePlace(String id);

  /// Update place rating
  Future<Either<AppException, void>> updatePlaceRating(
    String placeId,
    double newAvgRating,
    int newReviewCount,
  );
}
