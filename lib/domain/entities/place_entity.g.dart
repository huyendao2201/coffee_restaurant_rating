// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PlaceEntityImpl _$$PlaceEntityImplFromJson(Map<String, dynamic> json) =>
    _$PlaceEntityImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      ownerId: json['ownerId'] as String,
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      category: $enumDecodeNullable(_$PlaceCategoryEnumMap, json['category']) ??
          PlaceCategory.coffee,
      description: json['description'] as String?,
      phone: json['phone'] as String?,
      openingHours: (json['openingHours'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ),
      isApproved: json['isApproved'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$PlaceEntityImplToJson(_$PlaceEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address': instance.address,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'images': instance.images,
      'ownerId': instance.ownerId,
      'avgRating': instance.avgRating,
      'reviewCount': instance.reviewCount,
      'category': _$PlaceCategoryEnumMap[instance.category]!,
      'description': instance.description,
      'phone': instance.phone,
      'openingHours': instance.openingHours,
      'isApproved': instance.isApproved,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$PlaceCategoryEnumMap = {
  PlaceCategory.coffee: 'coffee',
  PlaceCategory.restaurant: 'restaurant',
  PlaceCategory.cafe: 'cafe',
  PlaceCategory.bakery: 'bakery',
  PlaceCategory.bar: 'bar',
  PlaceCategory.fastFood: 'fastFood',
  PlaceCategory.other: 'other',
};

_$LocationDataImpl _$$LocationDataImplFromJson(Map<String, dynamic> json) =>
    _$LocationDataImpl(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );

Map<String, dynamic> _$$LocationDataImplToJson(_$LocationDataImpl instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };
