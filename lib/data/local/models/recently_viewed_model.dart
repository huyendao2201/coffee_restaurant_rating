import 'package:hive/hive.dart';

part 'recently_viewed_model.g.dart';

/// Recently viewed place model for Hive local storage
@HiveType(typeId: 1)
class RecentlyViewedModel extends HiveObject {
  @HiveField(0)
  final String placeId;

  @HiveField(1)
  final String placeName;

  @HiveField(2)
  final String? placeImage;

  @HiveField(3)
  final String? placeAddress;

  @HiveField(4)
  final double avgRating;

  @HiveField(5)
  final DateTime viewedAt;

  @HiveField(6)
  final String? category;

  RecentlyViewedModel({
    required this.placeId,
    required this.placeName,
    this.placeImage,
    this.placeAddress,
    this.avgRating = 0.0,
    required this.viewedAt,
    this.category,
  });

  /// Create a copy with updated fields
  RecentlyViewedModel copyWith({
    String? placeId,
    String? placeName,
    String? placeImage,
    String? placeAddress,
    double? avgRating,
    DateTime? viewedAt,
    String? category,
  }) {
    return RecentlyViewedModel(
      placeId: placeId ?? this.placeId,
      placeName: placeName ?? this.placeName,
      placeImage: placeImage ?? this.placeImage,
      placeAddress: placeAddress ?? this.placeAddress,
      avgRating: avgRating ?? this.avgRating,
      viewedAt: viewedAt ?? this.viewedAt,
      category: category ?? this.category,
    );
  }

  @override
  String toString() => 'RecentlyViewedModel(placeId: $placeId, placeName: $placeName)';
}
