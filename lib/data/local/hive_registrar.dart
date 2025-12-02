import 'package:hive_flutter/hive_flutter.dart';
import 'models/search_history_model.dart';
import 'models/recently_viewed_model.dart';

/// Register all Hive adapters
/// Must be called before using any Hive boxes
class HiveRegistrar {
  static bool _isRegistered = false;

  /// Register all type adapters
  static void registerAdapters() {
    if (_isRegistered) return;

    // Register adapters
    Hive.registerAdapter(SearchHistoryModelAdapter());
    Hive.registerAdapter(RecentlyViewedModelAdapter());

    _isRegistered = true;
  }
}
