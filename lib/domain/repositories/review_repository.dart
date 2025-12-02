import 'package:dartz/dartz.dart';
import '../../shared/exceptions/app_exception.dart';
import '../entities/review_entity.dart';

/// Abstract review repository
abstract class ReviewRepository {
  /// Get reviews for a place with pagination
  Future<Either<AppException, List<ReviewEntity>>> getReviewsByPlace(
    String placeId, {
    int limit = 20,
    String? lastDocId,
  });

  /// Get reviews by user
  Future<Either<AppException, List<ReviewEntity>>> getReviewsByUser(
    String userId,
  );

  /// Get review by ID
  Future<Either<AppException, ReviewEntity>> getReviewById(String id);

  /// Create new review
  Future<Either<AppException, ReviewEntity>> createReview(ReviewEntity review);

  /// Update review
  Future<Either<AppException, ReviewEntity>> updateReview(ReviewEntity review);

  /// Delete review
  Future<Either<AppException, void>> deleteReview(String id);

  /// Add owner reply to review
  Future<Either<AppException, ReviewEntity>> addOwnerReply(
    String reviewId,
    String reply,
  );

  /// Get average rating for a place
  Future<Either<AppException, double>> getAverageRating(String placeId);
}
