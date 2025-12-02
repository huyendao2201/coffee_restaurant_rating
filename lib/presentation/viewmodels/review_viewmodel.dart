import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/review_repository.dart';
import '../../domain/repositories/place_repository.dart';
import '../../data/providers/repository_providers.dart';

/// Reviews state
class ReviewsState {
  final List<ReviewEntity> reviews;
  final bool isLoading;
  final bool hasMore;
  final String? error;
  final String? lastDocId;

  const ReviewsState({
    this.reviews = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.error,
    this.lastDocId,
  });

  ReviewsState copyWith({
    List<ReviewEntity>? reviews,
    bool? isLoading,
    bool? hasMore,
    String? error,
    String? lastDocId,
  }) {
    return ReviewsState(
      reviews: reviews ?? this.reviews,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      lastDocId: lastDocId ?? this.lastDocId,
    );
  }
}

/// Reviews ViewModel
class ReviewsViewModel extends StateNotifier<ReviewsState> {
  final ReviewRepository _reviewRepository;
  final PlaceRepository _placeRepository;
  final String placeId;

  ReviewsViewModel(
    this._reviewRepository,
    this._placeRepository,
    this.placeId,
  ) : super(const ReviewsState());

  Future<void> loadReviews({bool refresh = false}) async {
    if (state.isLoading) return;

    if (refresh) {
      state = const ReviewsState(isLoading: true);
    } else {
      if (!state.hasMore) return;
      state = state.copyWith(isLoading: true);
    }

    final result = await _reviewRepository.getReviewsByPlace(
      placeId,
      lastDocId: refresh ? null : state.lastDocId,
    );

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (reviews) {
        final newReviews = refresh ? reviews : [...state.reviews, ...reviews];
        state = state.copyWith(
          reviews: newReviews,
          isLoading: false,
          hasMore: reviews.length >= 20,
          lastDocId: reviews.isNotEmpty ? reviews.last.id : state.lastDocId,
        );
      },
    );
  }

  Future<bool> createReview(ReviewEntity review) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _reviewRepository.createReview(review);

    return await result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (newReview) async {
        // Update place rating
        final avgResult = await _reviewRepository.getAverageRating(placeId);
        avgResult.fold(
          (_) {},
          (avgRating) async {
            await _placeRepository.updatePlaceRating(
              placeId,
              avgRating,
              state.reviews.length + 1,
            );
          },
        );

        // Note: Notification is sent via Firebase Cloud Functions
        // when review document is created in Firestore

        state = state.copyWith(
          reviews: [newReview, ...state.reviews],
          isLoading: false,
        );
        return true;
      },
    );
  }

  Future<bool> updateReview(ReviewEntity review) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _reviewRepository.updateReview(review);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (updatedReview) {
        final updatedReviews = state.reviews.map((r) {
          return r.id == updatedReview.id ? updatedReview : r;
        }).toList();

        state = state.copyWith(reviews: updatedReviews, isLoading: false);
        return true;
      },
    );
  }

  Future<bool> deleteReview(String reviewId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _reviewRepository.deleteReview(reviewId);

    return await result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) async {
        // Update place rating
        final avgResult = await _reviewRepository.getAverageRating(placeId);
        avgResult.fold(
          (_) {},
          (avgRating) async {
            await _placeRepository.updatePlaceRating(
              placeId,
              avgRating,
              state.reviews.length - 1,
            );
          },
        );

        final updatedReviews =
            state.reviews.where((r) => r.id != reviewId).toList();
        state = state.copyWith(reviews: updatedReviews, isLoading: false);
        return true;
      },
    );
  }

  Future<bool> addOwnerReply(String reviewId, String reply) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _reviewRepository.addOwnerReply(reviewId, reply);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (updatedReview) {
        final updatedReviews = state.reviews.map((r) {
          return r.id == updatedReview.id ? updatedReview : r;
        }).toList();

        state = state.copyWith(reviews: updatedReviews, isLoading: false);
        return true;
      },
    );
  }

  /// Add a new review with rating, comment, and images
  Future<bool> addReview({
    required double rating,
    required String comment,
    List<String> images = const [],
  }) async {
    final review = ReviewEntity(
      id: '',
      placeId: placeId,
      userId: '', // Will be set by repository
      userName: '',
      userAvatar: null,
      rating: rating,
      comment: comment,
      images: images,
      createdAt: DateTime.now(),
    );
    return createReview(review);
  }

  /// Update an existing review
  Future<bool> editReview({
    required String reviewId,
    required double rating,
    required String comment,
    List<String> images = const [],
  }) async {
    final existingReview = state.reviews.firstWhere(
      (r) => r.id == reviewId,
      orElse: () => throw Exception('Review not found'),
    );
    
    final updatedReview = existingReview.copyWith(
      rating: rating,
      comment: comment,
      images: images,
    );
    return updateReview(updatedReview);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Reviews ViewModel Provider
final reviewsViewModelProvider =
    StateNotifierProvider.family<ReviewsViewModel, ReviewsState, String>(
  (ref, placeId) {
    final viewModel = ReviewsViewModel(
      ref.watch(reviewRepositoryProvider),
      ref.watch(placeRepositoryProvider),
      placeId,
    );
    viewModel.loadReviews();
    return viewModel;
  },
);

/// User reviews provider
final userReviewsProvider =
    FutureProvider.family<List<ReviewEntity>, String>((ref, userId) async {
  final repository = ref.watch(reviewRepositoryProvider);
  final result = await repository.getReviewsByUser(userId);

  return result.fold(
    (failure) => [],
    (reviews) => reviews,
  );
});
