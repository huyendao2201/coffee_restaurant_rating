// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NotificationEntityImpl _$$NotificationEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$NotificationEntityImpl(
      id: json['id'] as String,
      userId: json['userId'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      type: $enumDecodeNullable(_$NotificationTypeEnumMap, json['type']) ??
          NotificationType.other,
      placeId: json['placeId'] as String?,
      placeName: json['placeName'] as String?,
      reviewId: json['reviewId'] as String?,
      reportId: json['reportId'] as String?,
      imageUrl: json['imageUrl'] as String?,
      data: json['data'] as Map<String, dynamic>?,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$NotificationEntityImplToJson(
        _$NotificationEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'title': instance.title,
      'body': instance.body,
      'type': _$NotificationTypeEnumMap[instance.type]!,
      'placeId': instance.placeId,
      'placeName': instance.placeName,
      'reviewId': instance.reviewId,
      'reportId': instance.reportId,
      'imageUrl': instance.imageUrl,
      'data': instance.data,
      'isRead': instance.isRead,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$NotificationTypeEnumMap = {
  NotificationType.newReview: 'newReview',
  NotificationType.reviewReply: 'reviewReply',
  NotificationType.placeApproved: 'placeApproved',
  NotificationType.placeRejected: 'placeRejected',
  NotificationType.placeFeatured: 'placeFeatured',
  NotificationType.reportResolved: 'reportResolved',
  NotificationType.reportReceived: 'reportReceived',
  NotificationType.systemAnnouncement: 'systemAnnouncement',
  NotificationType.welcomeMessage: 'welcomeMessage',
  NotificationType.favoritePlaceUpdate: 'favoritePlaceUpdate',
  NotificationType.other: 'other',
};
