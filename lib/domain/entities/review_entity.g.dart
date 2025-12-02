// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReviewEntityImpl _$$ReviewEntityImplFromJson(Map<String, dynamic> json) =>
    _$ReviewEntityImpl(
      id: json['id'] as String,
      placeId: json['placeId'] as String,
      userId: json['userId'] as String,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      ownerReply: json['ownerReply'] as String?,
      ownerReplyAt: json['ownerReplyAt'] == null
          ? null
          : DateTime.parse(json['ownerReplyAt'] as String),
      userName: json['userName'] as String?,
      userAvatar: json['userAvatar'] as String?,
    );

Map<String, dynamic> _$$ReviewEntityImplToJson(_$ReviewEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'placeId': instance.placeId,
      'userId': instance.userId,
      'rating': instance.rating,
      'comment': instance.comment,
      'images': instance.images,
      'createdAt': instance.createdAt.toIso8601String(),
      'ownerReply': instance.ownerReply,
      'ownerReplyAt': instance.ownerReplyAt?.toIso8601String(),
      'userName': instance.userName,
      'userAvatar': instance.userAvatar,
    };
