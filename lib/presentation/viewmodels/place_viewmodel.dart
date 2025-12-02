import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/place_entity.dart';
import '../../domain/repositories/place_repository.dart';
import '../../shared/enums/place_category.dart';
import '../../data/providers/repository_providers.dart';

/// Places list state
class PlacesState {
  final List<PlaceEntity> places;
  final bool isLoading;
  final bool hasMore;
  final String? error;
  final String? lastDocId;

  const PlacesState({
    this.places = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.error,
    this.lastDocId,
  });

  PlacesState copyWith({
    List<PlaceEntity>? places,
    bool? isLoading,
    bool? hasMore,
    String? error,
    String? lastDocId,
  }) {
    return PlacesState(
      places: places ?? this.places,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      lastDocId: lastDocId ?? this.lastDocId,
    );
  }
}

/// Places ViewModel
class PlacesViewModel extends StateNotifier<PlacesState> {
  final PlaceRepository _placeRepository;
  PlaceCategory? _currentCategory;
  bool _isApproved = true; // Mặc định chỉ load quán đã duyệt

  PlacesViewModel(this._placeRepository) : super(const PlacesState());

  Future<void> loadPlaces({
    PlaceCategory? category,
    bool? isApproved,
    bool refresh = false,
  }) async {
    if (state.isLoading) return;

    if (refresh) {
      _currentCategory = category;
      _isApproved = isApproved ?? true; // Mặc định true nếu không truyền
      state = const PlacesState(isLoading: true);
    } else {
      if (!state.hasMore) return;
      state = state.copyWith(isLoading: true);
    }

    final result = await _placeRepository.getPlaces(
      category: _currentCategory,
      isApproved: _isApproved,
      lastDocId: refresh ? null : state.lastDocId,
    );

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (places) {
        final newPlaces = refresh ? places : [...state.places, ...places];
        state = state.copyWith(
          places: newPlaces,
          isLoading: false,
          hasMore: places.length >= 20,
          lastDocId: places.isNotEmpty ? places.last.id : state.lastDocId,
        );
      },
    );
  }

  Future<void> refresh() async {
    await loadPlaces(
      category: _currentCategory,
      isApproved: _isApproved,
      refresh: true,
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Places ViewModel Provider
final placesViewModelProvider =
    StateNotifierProvider<PlacesViewModel, PlacesState>((ref) {
  return PlacesViewModel(ref.watch(placeRepositoryProvider));
});

/// Single place state
class PlaceDetailState {
  final PlaceEntity? place;
  final bool isLoading;
  final String? error;

  const PlaceDetailState({
    this.place,
    this.isLoading = false,
    this.error,
  });

  PlaceDetailState copyWith({
    PlaceEntity? place,
    bool? isLoading,
    String? error,
  }) {
    return PlaceDetailState(
      place: place ?? this.place,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Place Detail ViewModel
class PlaceDetailViewModel extends StateNotifier<PlaceDetailState> {
  final PlaceRepository _placeRepository;

  PlaceDetailViewModel(this._placeRepository) : super(const PlaceDetailState());

  Future<void> loadPlace(String placeId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _placeRepository.getPlaceById(placeId);

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (place) {
        state = state.copyWith(place: place, isLoading: false);
      },
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Place Detail Provider
final placeDetailViewModelProvider =
    StateNotifierProvider.family<PlaceDetailViewModel, PlaceDetailState, String>(
  (ref, placeId) {
    final viewModel = PlaceDetailViewModel(ref.watch(placeRepositoryProvider));
    viewModel.loadPlace(placeId);
    return viewModel;
  },
);

/// Search places provider
final searchPlacesProvider =
    FutureProvider.family<List<PlaceEntity>, String>((ref, query) async {
  if (query.isEmpty) return [];

  final repository = ref.watch(placeRepositoryProvider);
  final result = await repository.searchPlaces(query);

  return result.fold(
    (failure) => [],
    (places) => places,
  );
});

/// Nearby places provider
final nearbyPlacesProvider = FutureProvider.family<List<PlaceEntity>,
    ({double lat, double lng, double radius})>((ref, params) async {
  final repository = ref.watch(placeRepositoryProvider);
  final result = await repository.getNearbyPlaces(
    latitude: params.lat,
    longitude: params.lng,
    radiusInKm: params.radius,
  );

  return result.fold(
    (failure) => [],
    (places) => places,
  );
});

/// Owner places provider
final ownerPlacesProvider =
    FutureProvider.family<List<PlaceEntity>, String>((ref, ownerId) async {
  final repository = ref.watch(placeRepositoryProvider);
  final result = await repository.getPlacesByOwner(ownerId);

  return result.fold(
    (failure) => [],
    (places) => places,
  );
});
