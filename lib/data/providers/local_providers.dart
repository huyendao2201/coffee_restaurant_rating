import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../local/models/search_history_model.dart';
import '../local/models/recently_viewed_model.dart';
import '../local/repositories/search_history_repository.dart';
import '../local/repositories/recently_viewed_repository.dart';

// ==================== SINGLETON REPOSITORIES ====================

/// Singleton instances to ensure Hive boxes are reused
final _searchHistoryRepo = SearchHistoryRepository();
final _recentlyViewedRepo = RecentlyViewedRepository();

/// Search History Repository Provider
final searchHistoryRepositoryProvider = Provider<SearchHistoryRepository>((ref) {
  return _searchHistoryRepo;
});

/// Recently Viewed Repository Provider
final recentlyViewedRepositoryProvider = Provider<RecentlyViewedRepository>((ref) {
  return _recentlyViewedRepo;
});

// ==================== SEARCH HISTORY ====================

/// Search history list provider
final searchHistoryProvider = FutureProvider<List<SearchHistoryModel>>((ref) async {
  final repo = ref.watch(searchHistoryRepositoryProvider);
  await repo.init();
  return repo.getAll();
});

/// Search suggestions provider (filtered by prefix)
final searchSuggestionsProvider = FutureProvider.family<List<SearchHistoryModel>, String>(
  (ref, prefix) async {
    final repo = ref.watch(searchHistoryRepositoryProvider);
    await repo.init();
    return repo.getSuggestions(prefix);
  },
);

/// Most searched queries provider
final mostSearchedProvider = FutureProvider<List<SearchHistoryModel>>((ref) async {
  final repo = ref.watch(searchHistoryRepositoryProvider);
  await repo.init();
  return repo.getMostSearched(limit: 5);
});

// ==================== RECENTLY VIEWED ====================

/// Recently viewed places provider
final recentlyViewedProvider = FutureProvider<List<RecentlyViewedModel>>((ref) async {
  final repo = ref.watch(recentlyViewedRepositoryProvider);
  await repo.init();
  return repo.getAll();
});

/// Recent places (limited) provider
final recentPlacesProvider = FutureProvider.family<List<RecentlyViewedModel>, int>(
  (ref, limit) async {
    final repo = ref.watch(recentlyViewedRepositoryProvider);
    await repo.init();
    return repo.getRecent(limit: limit);
  },
);

// ==================== NOTIFIERS ====================

/// Search History Notifier for managing state
class SearchHistoryNotifier extends StateNotifier<AsyncValue<List<SearchHistoryModel>>> {
  final SearchHistoryRepository _repository;

  SearchHistoryNotifier(this._repository) : super(const AsyncValue.loading()) {
    debugPrint('🔍 SearchHistoryNotifier: Initializing...');
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      debugPrint('🔍 SearchHistoryNotifier: Loading history...');
      await _repository.init();
      final history = await _repository.getAll();
      debugPrint('🔍 SearchHistoryNotifier: Loaded ${history.length} items');
      state = AsyncValue.data(history);
    } catch (e, st) {
      debugPrint('🔍 SearchHistoryNotifier: Error loading - $e');
      state = AsyncValue.error(e, st);
    }
  }

  /// Add a search query
  Future<void> addSearch(String query) async {
    try {
      debugPrint('🔍 SearchHistoryNotifier: Adding "$query"');
      await _repository.init();
      await _repository.addSearch(query);
      await _loadHistory();
    } catch (e) {
      debugPrint('🔍 SearchHistoryNotifier: Error adding - $e');
    }
  }

  /// Delete a search entry
  Future<void> deleteSearch(String id) async {
    try {
      await _repository.delete(id);
      await _loadHistory();
    } catch (e) {
      // Ignore errors
    }
  }

  /// Clear all history
  Future<void> clearAll() async {
    try {
      await _repository.clearAll();
      state = const AsyncValue.data([]);
    } catch (e) {
      // Ignore errors
    }
  }

  /// Refresh history
  Future<void> refresh() async {
    await _loadHistory();
  }
}

/// Search History Notifier Provider
final searchHistoryNotifierProvider = StateNotifierProvider<SearchHistoryNotifier, AsyncValue<List<SearchHistoryModel>>>(
  (ref) => SearchHistoryNotifier(ref.watch(searchHistoryRepositoryProvider)),
);

/// Recently Viewed Notifier for managing state
class RecentlyViewedNotifier extends StateNotifier<AsyncValue<List<RecentlyViewedModel>>> {
  final RecentlyViewedRepository _repository;

  RecentlyViewedNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    try {
      await _repository.init();
      final recent = await _repository.getAll();
      state = AsyncValue.data(recent);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Add a place to recently viewed
  Future<void> addPlace(RecentlyViewedModel place) async {
    try {
      await _repository.addFromModel(place);
      await _loadRecent();
    } catch (e) {
      // Ignore errors
    }
  }

  /// Delete a recently viewed entry
  Future<void> deletePlace(String placeId) async {
    try {
      await _repository.delete(placeId);
      await _loadRecent();
    } catch (e) {
      // Ignore errors
    }
  }

  /// Clear all recently viewed
  Future<void> clearAll() async {
    try {
      await _repository.clearAll();
      state = const AsyncValue.data([]);
    } catch (e) {
      // Ignore errors
    }
  }

  /// Refresh recently viewed
  Future<void> refresh() async {
    await _loadRecent();
  }
}

/// Recently Viewed Notifier Provider
final recentlyViewedNotifierProvider = StateNotifierProvider<RecentlyViewedNotifier, AsyncValue<List<RecentlyViewedModel>>>(
  (ref) => RecentlyViewedNotifier(ref.watch(recentlyViewedRepositoryProvider)),
);
