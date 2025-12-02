import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/place_entity.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../../data/providers/repository_providers.dart';
import 'auth_viewmodel.dart';

/// Favorites state
class FavoritesState {
  final List<PlaceEntity> favorites;
  final Set<String> favoriteIds;
  final bool isLoading;
  final String? error;

  const FavoritesState({
    this.favorites = const [],
    this.favoriteIds = const {},
    this.isLoading = false,
    this.error,
  });

  FavoritesState copyWith({
    List<PlaceEntity>? favorites,
    Set<String>? favoriteIds,
    bool? isLoading,
    String? error,
  }) {
    return FavoritesState(
      favorites: favorites ?? this.favorites,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Favorites ViewModel
class FavoritesViewModel extends StateNotifier<FavoritesState> {
  final FavoriteRepository _favoriteRepository;
  final String? userId;
  bool _isInitialized = false;

  FavoritesViewModel(this._favoriteRepository, this.userId)
      : super(const FavoritesState());

  Future<void> loadFavorites() async {
    if (userId == null) {
      print('⚠️ Cannot load favorites: userId is null');
      return;
    }
    
    // Prevent duplicate loading
    if (state.isLoading) {
      print('⏳ Already loading favorites...');
      return;
    }

    print('🔄 Loading favorites for user: $userId');
    state = state.copyWith(isLoading: true, error: null);

    final result = await _favoriteRepository.getFavorites(userId!);

    result.fold(
      (failure) {
        print('❌ Failed to load favorites: ${failure.message}');
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (favorites) {
        print('✅ Loaded ${favorites.length} favorites');
        state = state.copyWith(
          favorites: favorites,
          favoriteIds: favorites.map((p) => p.id).toSet(),
          isLoading: false,
        );
        _isInitialized = true;
      },
    );
  }
  
  bool get isInitialized => _isInitialized;

  Future<bool> toggleFavorite(String placeId) async {
    if (userId == null) return false;

    final result = await _favoriteRepository.toggleFavorite(userId!, placeId);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (isFavorite) {
        final newFavoriteIds = Set<String>.from(state.favoriteIds);
        if (isFavorite) {
          newFavoriteIds.add(placeId);
        } else {
          newFavoriteIds.remove(placeId);
          // Remove from favorites list
          final newFavorites =
              state.favorites.where((p) => p.id != placeId).toList();
          state = state.copyWith(
            favorites: newFavorites,
            favoriteIds: newFavoriteIds,
          );
          return isFavorite;
        }
        state = state.copyWith(favoriteIds: newFavoriteIds);
        return isFavorite;
      },
    );
  }

  bool isFavorite(String placeId) {
    return state.favoriteIds.contains(placeId);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Favorites ViewModel Provider
final favoritesViewModelProvider =
    StateNotifierProvider<FavoritesViewModel, FavoritesState>((ref) {
  final user = ref.watch(currentUserProvider);
  print('🔄 Creating FavoritesViewModel for user: ${user?.id}');
  
  final viewModel = FavoritesViewModel(
    ref.watch(favoriteRepositoryProvider),
    user?.id,
  );
  
  // Auto load when user is available
  if (user != null) {
    // Use Future.microtask to avoid calling during build
    Future.microtask(() {
      if (!viewModel.isInitialized) {
        viewModel.loadFavorites();
      }
    });
  }
  
  return viewModel;
});

/// Is favorite provider
final isFavoriteProvider =
    Provider.family<bool, String>((ref, placeId) {
  return ref.watch(favoritesViewModelProvider).favoriteIds.contains(placeId);
});
