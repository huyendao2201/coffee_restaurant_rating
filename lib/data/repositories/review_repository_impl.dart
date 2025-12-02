import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/review_repository.dart';
import '../../shared/constants/firestore_constants.dart';
import '../../shared/exceptions/app_exception.dart';
import '../services/firestore_service.dart';

/// Review repository implementation
class ReviewRepositoryImpl implements ReviewRepository {
  final FirestoreService _firestoreService;

  ReviewRepositoryImpl({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  @override
  Future<Either<AppException, List<ReviewEntity>>> getReviewsByPlace(
    String placeId, {
    int limit = 20,
    String? lastDocId,
  }) async {
    try {
      DocumentSnapshot? startAfter;
      if (lastDocId != null) {
        startAfter = await _firestoreService
            .collection(FirestoreConstants.reviews)
            .doc(lastDocId)
            .get();
      }

      final snapshot = await _firestoreService.getDocuments(
        FirestoreConstants.reviews,
        filters: [
          QueryFilter(
            field: FirestoreConstants.reviewPlaceId,
            operator: FilterOperator.isEqualTo,
            value: placeId,
          ),
        ],
        orderBy: FirestoreConstants.reviewCreatedAt,
        descending: true,
        limit: limit,
        startAfter: startAfter,
      );

      final reviews = await Future.wait(
        snapshot.docs.map((doc) => _mapDocToReviewWithUser(doc)),
      );

      return Right(reviews);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể tải đánh giá',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, List<ReviewEntity>>> getReviewsByUser(
    String userId,
  ) async {
    try {
      final snapshot = await _firestoreService.getDocuments(
        FirestoreConstants.reviews,
        filters: [
          QueryFilter(
            field: FirestoreConstants.reviewUserId,
            operator: FilterOperator.isEqualTo,
            value: userId,
          ),
        ],
        orderBy: FirestoreConstants.reviewCreatedAt,
        descending: true,
      );

      final reviews = snapshot.docs.map(_mapDocToReview).toList();
      return Right(reviews);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể tải đánh giá',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, ReviewEntity>> getReviewById(String id) async {
    try {
      final doc = await _firestoreService.getDocument(
        FirestoreConstants.reviews,
        id,
      );

      if (!doc.exists) {
        return Left(const FirestoreException(
          message: 'Không tìm thấy đánh giá',
        ));
      }

      return Right(await _mapDocToReviewWithUser(doc));
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể tải đánh giá',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, ReviewEntity>> createReview(
    ReviewEntity review,
  ) async {
    try {
      // Get current user ID from Firebase Auth
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        return Left(const FirestoreException(
          message: 'Bạn cần đăng nhập để đánh giá',
        ));
      }

      final data = _reviewToMap(review);
      // Override userId with current user
      data[FirestoreConstants.reviewUserId] = currentUser.uid;
      data[FirestoreConstants.reviewCreatedAt] = FieldValue.serverTimestamp();

      print('📝 Creating review: placeId=${review.placeId}, userId=${currentUser.uid}');

      final docRef = await _firestoreService.createDocument(
        FirestoreConstants.reviews,
        data,
      );

      print('✅ Review created with ID: ${docRef.id}');

      final doc = await docRef.get();
      return Right(await _mapDocToReviewWithUser(doc));
    } on AppException catch (e) {
      print('❌ AppException creating review: ${e.message}');
      return Left(e);
    } catch (e) {
      print('❌ Error creating review: $e');
      return Left(FirestoreException(
        message: 'Không thể tạo đánh giá: $e',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, ReviewEntity>> updateReview(
    ReviewEntity review,
  ) async {
    try {
      final data = {
        FirestoreConstants.reviewRating: review.rating,
        FirestoreConstants.reviewComment: review.comment,
        FirestoreConstants.reviewImages: review.images,
      };

      await _firestoreService.updateDocument(
        FirestoreConstants.reviews,
        review.id,
        data,
      );

      final doc = await _firestoreService.getDocument(
        FirestoreConstants.reviews,
        review.id,
      );

      return Right(await _mapDocToReviewWithUser(doc));
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể cập nhật đánh giá',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> deleteReview(String id) async {
    try {
      await _firestoreService.deleteDocument(FirestoreConstants.reviews, id);
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể xóa đánh giá',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, ReviewEntity>> addOwnerReply(
    String reviewId,
    String reply,
  ) async {
    try {
      await _firestoreService.updateDocument(
        FirestoreConstants.reviews,
        reviewId,
        {
          FirestoreConstants.reviewOwnerReply: reply,
          FirestoreConstants.reviewOwnerReplyAt: FieldValue.serverTimestamp(),
        },
      );

      final doc = await _firestoreService.getDocument(
        FirestoreConstants.reviews,
        reviewId,
      );

      return Right(await _mapDocToReviewWithUser(doc));
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể trả lời đánh giá',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, double>> getAverageRating(String placeId) async {
    try {
      final snapshot = await _firestoreService.getDocuments(
        FirestoreConstants.reviews,
        filters: [
          QueryFilter(
            field: FirestoreConstants.reviewPlaceId,
            operator: FilterOperator.isEqualTo,
            value: placeId,
          ),
        ],
      );

      if (snapshot.docs.isEmpty) {
        return const Right(0.0);
      }

      final totalRating = snapshot.docs.fold<int>(
        0,
        (sum, doc) => sum + (doc.data()[FirestoreConstants.reviewRating] as int? ?? 0),
      );

      return Right(totalRating / snapshot.docs.length);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể tính đánh giá trung bình',
        originalError: e,
      ));
    }
  }

  ReviewEntity _mapDocToReview(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ReviewEntity(
      id: doc.id,
      placeId: data[FirestoreConstants.reviewPlaceId] ?? '',
      userId: data[FirestoreConstants.reviewUserId] ?? '',
      rating: data[FirestoreConstants.reviewRating] ?? 0,
      comment: data[FirestoreConstants.reviewComment] ?? '',
      images: List<String>.from(data[FirestoreConstants.reviewImages] ?? []),
      createdAt: (data[FirestoreConstants.reviewCreatedAt] as Timestamp?)
              ?.toDate() ??
          DateTime.now(),
      ownerReply: data[FirestoreConstants.reviewOwnerReply],
      ownerReplyAt:
          (data[FirestoreConstants.reviewOwnerReplyAt] as Timestamp?)?.toDate(),
    );
  }

  Future<ReviewEntity> _mapDocToReviewWithUser(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final review = _mapDocToReview(doc);

    try {
      final userDoc = await _firestoreService.getDocument(
        FirestoreConstants.users,
        review.userId,
      );

      if (userDoc.exists) {
        final userData = userDoc.data()!;
        return review.copyWith(
          userName: userData[FirestoreConstants.userName],
          userAvatar: userData[FirestoreConstants.userAvatar],
        );
      }
    } catch (_) {}

    return review;
  }

  Map<String, dynamic> _reviewToMap(ReviewEntity review) {
    return {
      FirestoreConstants.reviewPlaceId: review.placeId,
      FirestoreConstants.reviewUserId: review.userId,
      FirestoreConstants.reviewRating: review.rating,
      FirestoreConstants.reviewComment: review.comment,
      FirestoreConstants.reviewImages: review.images,
    };
  }
}
