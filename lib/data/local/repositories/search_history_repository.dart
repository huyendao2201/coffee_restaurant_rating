import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/search_history_model.dart';

/// Repository for managing search history in local storage (Hive)
class SearchHistoryRepository {
  static const String _boxName = 'search_history';
  static const int _maxHistoryItems = 20;

  Box<SearchHistoryModel>? _box;

  /// Initialize the repository and open the Hive box
  Future<void> init() async {
    if (_box != null && _box!.isOpen) return;
    _box = await Hive.openBox<SearchHistoryModel>(_boxName);
  }

  /// Ensure box is initialized
  Future<Box<SearchHistoryModel>> _getBox() async {
    if (_box == null || !_box!.isOpen) {
      await init();
    }
    return _box!;
  }

  // ==================== CREATE ====================

  /// Add a new search query to history
  Future<SearchHistoryModel> addSearch(String query) async {
    final box = await _getBox();
    final trimmedQuery = query.trim();
    
    if (trimmedQuery.isEmpty) {
      throw Exception('Query cannot be empty');
    }

    // Check if query already exists (case-insensitive)
    final existingIndex = box.values.toList().indexWhere(
      (item) => item.query.toLowerCase() == trimmedQuery.toLowerCase(),
    );

    if (existingIndex != -1) {
      // Update existing entry
      final existing = box.getAt(existingIndex)!;
      final updated = existing.copyWith(
        query: trimmedQuery, // Keep the latest casing
        searchedAt: DateTime.now(),
        searchCount: existing.searchCount + 1,
      );
      await box.putAt(existingIndex, updated);
      return updated;
    }

    // Create new entry
    final newHistory = SearchHistoryModel(
      id: const Uuid().v4(),
      query: trimmedQuery, // Keep original casing
      searchedAt: DateTime.now(),
    );

    await box.add(newHistory);

    // Remove oldest items if exceeds max
    await _trimHistory();

    return newHistory;
  }

  // ==================== READ ====================

  /// Get all search history sorted by most recent
  Future<List<SearchHistoryModel>> getAll() async {
    final box = await _getBox();
    final items = box.values.toList();
    items.sort((a, b) => b.searchedAt.compareTo(a.searchedAt));
    return items;
  }

  /// Get search history matching a prefix (for suggestions)
  Future<List<SearchHistoryModel>> getSuggestions(String prefix) async {
    final box = await _getBox();
    final trimmedPrefix = prefix.trim().toLowerCase();
    
    if (trimmedPrefix.isEmpty) {
      return getAll();
    }

    final items = box.values
        .where((item) => item.query.toLowerCase().startsWith(trimmedPrefix))
        .toList();
    items.sort((a, b) => b.searchedAt.compareTo(a.searchedAt));
    return items;
  }

  /// Get most frequently searched queries
  Future<List<SearchHistoryModel>> getMostSearched({int limit = 5}) async {
    final box = await _getBox();
    final items = box.values.toList();
    items.sort((a, b) => b.searchCount.compareTo(a.searchCount));
    return items.take(limit).toList();
  }

  /// Get search history by ID
  Future<SearchHistoryModel?> getById(String id) async {
    final box = await _getBox();
    try {
      return box.values.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  // ==================== UPDATE ====================

  /// Update a search history entry
  Future<SearchHistoryModel?> update(String id, {String? query}) async {
    final box = await _getBox();
    final index = box.values.toList().indexWhere((item) => item.id == id);
    
    if (index == -1) return null;

    final existing = box.getAt(index)!;
    final updated = existing.copyWith(
      query: query ?? existing.query,
      searchedAt: DateTime.now(),
    );
    
    await box.putAt(index, updated);
    return updated;
  }

  // ==================== DELETE ====================

  /// Delete a search history entry by ID
  Future<bool> delete(String id) async {
    final box = await _getBox();
    final index = box.values.toList().indexWhere((item) => item.id == id);
    
    if (index == -1) return false;

    await box.deleteAt(index);
    return true;
  }

  /// Delete a search history entry by query
  Future<bool> deleteByQuery(String query) async {
    final box = await _getBox();
    final trimmedQuery = query.trim().toLowerCase();
    final index = box.values.toList().indexWhere(
      (item) => item.query.toLowerCase() == trimmedQuery,
    );
    
    if (index == -1) return false;

    await box.deleteAt(index);
    return true;
  }

  /// Clear all search history
  Future<void> clearAll() async {
    final box = await _getBox();
    await box.clear();
  }

  // ==================== HELPERS ====================

  /// Trim history to max items
  Future<void> _trimHistory() async {
    final box = await _getBox();
    if (box.length <= _maxHistoryItems) return;

    final items = box.values.toList();
    items.sort((a, b) => b.searchedAt.compareTo(a.searchedAt));

    // Keep only the most recent items
    final toDelete = items.skip(_maxHistoryItems).toList();
    for (final item in toDelete) {
      final index = box.values.toList().indexWhere((i) => i.id == item.id);
      if (index != -1) {
        await box.deleteAt(index);
      }
    }
  }

  /// Get the count of history items
  Future<int> getCount() async {
    final box = await _getBox();
    return box.length;
  }

  /// Close the box
  Future<void> close() async {
    await _box?.close();
    _box = null;
  }
}
