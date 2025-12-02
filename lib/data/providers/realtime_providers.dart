import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/place_entity.dart';
import '../../domain/entities/review_entity.dart';
import '../../shared/enums/place_category.dart';
import '../../presentation/viewmodels/auth_viewmodel.dart';
import '../services/realtime_service.dart';

/// RealtimeService provider
final realtimeServiceProvider = Provider<RealtimeService>((ref) {
  return realtimeService;
});

// ==================== PLACES PROVIDERS ====================

/// Real-time stream of approved places
final realtimePlacesProvider = StreamProvider.family<List<PlaceEntity>, PlaceCategory?>(
  (ref, category) {
    return realtimeService.watchApprovedPlaces(category: category);
  },
);

/// Real-time stream of a single place
final realtimePlaceProvider = StreamProvider.family<PlaceEntity?, String>(
  (ref, placeId) {
    return realtimeService.watchPlace(placeId);
  },
);

/// Real-time stream of places by owner
final realtimeOwnerPlacesProvider = StreamProvider.family<List<PlaceEntity>, String>(
  (ref, ownerId) {
    return realtimeService.watchPlacesByOwner(ownerId);
  },
);

/// Real-time stream of current user's places
final realtimeMyPlacesProvider = StreamProvider<List<PlaceEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return realtimeService.watchPlacesByOwner(user.id);
});

/// Real-time stream of pending places (admin)
final realtimePendingPlacesProvider = StreamProvider<List<PlaceEntity>>((ref) {
  return realtimeService.watchPendingPlaces();
});

// ==================== REVIEWS PROVIDERS ====================

/// Real-time stream of reviews for a place
final realtimeReviewsProvider = StreamProvider.family<List<ReviewEntity>, String>(
  (ref, placeId) {
    return realtimeService.watchReviewsByPlace(placeId);
  },
);

/// Real-time stream of current user's reviews
final realtimeMyReviewsProvider = StreamProvider<List<ReviewEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return realtimeService.watchReviewsByUser(user.id);
});

// ==================== FAVORITES PROVIDERS ====================

/// Real-time stream of favorite place IDs
final realtimeFavoriteIdsProvider = StreamProvider<Set<String>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value({});
  return realtimeService.watchFavoriteIds(user.id);
});

/// Real-time stream of favorite places
final realtimeFavoritesProvider = StreamProvider<List<PlaceEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return realtimeService.watchFavorites(user.id);
});

/// Check if a place is favorite (real-time)
final isPlaceFavoriteProvider = Provider.family<bool, String>((ref, placeId) {
  final favoriteIds = ref.watch(realtimeFavoriteIdsProvider);
  return favoriteIds.when(
    data: (ids) => ids.contains(placeId),
    loading: () => false,
    error: (_, __) => false,
  );
});

// ==================== ADMIN STATS PROVIDERS ====================

/// Real-time pending places count
final realtimePendingCountProvider = StreamProvider<int>((ref) {
  return realtimeService.watchPendingPlacesCount();
});

/// Real-time approved places count
final realtimeApprovedCountProvider = StreamProvider<int>((ref) {
  return realtimeService.watchApprovedPlacesCount();
});
