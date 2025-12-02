import 'package:hive/hive.dart';

part 'search_history_model.g.dart';

/// Search history model for Hive local storage
@HiveType(typeId: 0)
class SearchHistoryModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String query;

  @HiveField(2)
  final DateTime searchedAt;

  @HiveField(3)
  final int searchCount;

  SearchHistoryModel({
    required this.id,
    required this.query,
    required this.searchedAt,
    this.searchCount = 1,
  });

  /// Create a copy with updated fields
  SearchHistoryModel copyWith({
    String? id,
    String? query,
    DateTime? searchedAt,
    int? searchCount,
  }) {
    return SearchHistoryModel(
      id: id ?? this.id,
      query: query ?? this.query,
      searchedAt: searchedAt ?? this.searchedAt,
      searchCount: searchCount ?? this.searchCount,
    );
  }

  @override
  String toString() => 'SearchHistoryModel(query: $query, searchedAt: $searchedAt)';
}
