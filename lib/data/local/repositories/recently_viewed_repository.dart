import 'package:hive/hive.dart';
import '../models/recently_viewed_model.dart';
import '../../../domain/entities/place_entity.dart';

/// Repository for managing recently viewed places in local storage (Hive)
class RecentlyViewedRepository {
  static const String _boxName = 'recently_viewed';
  static const int _maxRecentItems = 20;

  Box<RecentlyViewedModel>? _box;

  /// Initialize the repository and open the Hive box
  Future<void> init() async {
    if (_box != null && _box!.isOpen) return;
    _box = await Hive.openBox<RecentlyViewedModel>(_boxName);
  }

  /// Ensure box is initialized
  Future<Box<RecentlyViewedModel>> _getBox() async {
    if (_box == null || !_box!.isOpen) {
      await init();
    }
    return _box!;
  }

  // ==================== CREATE ====================

  /// Add a place to recently viewed
  Future<RecentlyViewedModel> addRecentlyViewed(PlaceEntity place) async {
    final box = await _getBox();

    // Check if place already exists
    final existingIndex = box.values.toList().indexWhere(
      (item) => item.placeId == place.id,
    );

    if (existingIndex != -1) {
      // Update existing entry with new timestamp
      final updated = RecentlyViewedModel(
        placeId: place.id,
        placeName: place.name,
        placeImage: place.images.isNotEmpty ? place.images.first : null,
        placeAddress: place.address,
        avgRating: place.avgRating,
        viewedAt: DateTime.now(),
        category: place.category.name,
      );
      await box.putAt(existingIndex, updated);
      return updated;
    }

    // Create new entry
    final newEntry = RecentlyViewedModel(
      placeId: place.id,
      placeName: place.name,
      placeImage: place.images.isNotEmpty ? place.images.first : null,
      placeAddress: place.address,
      avgRating: place.avgRating,
      viewedAt: DateTime.now(),
      category: place.category.name,
    );

    await box.add(newEntry);

    // Remove oldest items if exceeds max
    await _trimHistory();

    return newEntry;
  }

  /// Add from model directly
  Future<RecentlyViewedModel> addFromModel(RecentlyViewedModel model) async {
    final box = await _getBox();

    // Check if place already exists
    final existingIndex = box.values.toList().indexWhere(
      (item) => item.placeId == model.placeId,
    );

    if (existingIndex != -1) {
      // Update existing entry
      final updated = model.copyWith(viewedAt: DateTime.now());
      await box.putAt(existingIndex, updated);
      return updated;
    }

    await box.add(model);
    await _trimHistory();
    return model;
  }

  // ==================== READ ====================

  /// Get all recently viewed places sorted by most recent
  Future<List<RecentlyViewedModel>> getAll() async {
    final box = await _getBox();
    final items = box.values.toList();
    items.sort((a, b) => b.viewedAt.compareTo(a.viewedAt));
    return items;
  }

  /// Get recently viewed places with limit
  Future<List<RecentlyViewedModel>> getRecent({int limit = 10}) async {
    final all = await getAll();
    return all.take(limit).toList();
  }

  /// Get a recently viewed place by ID
  Future<RecentlyViewedModel?> getByPlaceId(String placeId) async {
    final box = await _getBox();
    try {
      return box.values.firstWhere((item) => item.placeId == placeId);
    } catch (_) {
      return null;
    }
  }

  /// Check if a place is in recently viewed
  Future<bool> isRecentlyViewed(String placeId) async {
    final item = await getByPlaceId(placeId);
    return item != null;
  }

  // ==================== UPDATE ====================

  /// Update a recently viewed entry
  Future<RecentlyViewedModel?> update(
    String placeId, {
    String? placeName,
    String? placeImage,
    String? placeAddress,
    double? avgRating,
    String? category,
  }) async {
    final box = await _getBox();
    final index = box.values.toList().indexWhere(
      (item) => item.placeId == placeId,
    );

    if (index == -1) return null;

    final existing = box.getAt(index)!;
    final updated = existing.copyWith(
      placeName: placeName,
      placeImage: placeImage,
      placeAddress: placeAddress,
      avgRating: avgRating,
      category: category,
      viewedAt: DateTime.now(),
    );

    await box.putAt(index, updated);
    return updated;
  }

  // ==================== DELETE ====================

  /// Delete a recently viewed entry by place ID
  Future<bool> delete(String placeId) async {
    final box = await _getBox();
    final index = box.values.toList().indexWhere(
      (item) => item.placeId == placeId,
    );

    if (index == -1) return false;

    await box.deleteAt(index);
    return true;
  }

  /// Clear all recently viewed
  Future<void> clearAll() async {
    final box = await _getBox();
    await box.clear();
  }

  // ==================== HELPERS ====================

  /// Trim history to max items
  Future<void> _trimHistory() async {
    final box = await _getBox();
    if (box.length <= _maxRecentItems) return;

    final items = box.values.toList();
    items.sort((a, b) => b.viewedAt.compareTo(a.viewedAt));

    // Keep only the most recent items
    final toDelete = items.skip(_maxRecentItems).toList();
    for (final item in toDelete) {
      final index = box.values.toList().indexWhere(
        (i) => i.placeId == item.placeId,
      );
      if (index != -1) {
        await box.deleteAt(index);
      }
    }
  }

  /// Get the count of recently viewed items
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
