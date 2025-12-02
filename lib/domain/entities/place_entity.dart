import 'package:freezed_annotation/freezed_annotation.dart';
import '../../shared/enums/place_category.dart';

part 'place_entity.freezed.dart';
part 'place_entity.g.dart';

/// Place entity
@freezed
class PlaceEntity with _$PlaceEntity {
  const factory PlaceEntity({
    required String id,
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    @Default([]) List<String> images,
    required String ownerId,
    @Default(0.0) double avgRating,
    @Default(0) int reviewCount,
    @Default(PlaceCategory.coffee) PlaceCategory category,
    String? description,
    String? phone,
    Map<String, String>? openingHours,
    @Default(false) bool isApproved,
    required DateTime createdAt,
  }) = _PlaceEntity;

  factory PlaceEntity.fromJson(Map<String, dynamic> json) =>
      _$PlaceEntityFromJson(json);
}

/// Location data
@freezed
class LocationData with _$LocationData {
  const factory LocationData({
    required double latitude,
    required double longitude,
  }) = _LocationData;

  factory LocationData.fromJson(Map<String, dynamic> json) =>
      _$LocationDataFromJson(json);
}
