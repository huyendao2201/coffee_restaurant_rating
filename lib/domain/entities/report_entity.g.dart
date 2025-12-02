// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReportEntityImpl _$$ReportEntityImplFromJson(Map<String, dynamic> json) =>
    _$ReportEntityImpl(
      id: json['id'] as String,
      type: $enumDecode(_$ReportTypeEnumMap, json['type']),
      placeId: json['placeId'] as String,
      reviewId: json['reviewId'] as String?,
      userId: json['userId'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: $enumDecodeNullable(_$ReportStatusEnumMap, json['status']) ??
          ReportStatus.pending,
    );

Map<String, dynamic> _$$ReportEntityImplToJson(_$ReportEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$ReportTypeEnumMap[instance.type]!,
      'placeId': instance.placeId,
      'reviewId': instance.reviewId,
      'userId': instance.userId,
      'message': instance.message,
      'createdAt': instance.createdAt.toIso8601String(),
      'status': _$ReportStatusEnumMap[instance.status]!,
    };

const _$ReportTypeEnumMap = {
  ReportType.wrongInfo: 'wrongInfo',
  ReportType.closed: 'closed',
  ReportType.spam: 'spam',
  ReportType.inappropriate: 'inappropriate',
  ReportType.other: 'other',
};

const _$ReportStatusEnumMap = {
  ReportStatus.pending: 'pending',
  ReportStatus.reviewed: 'reviewed',
  ReportStatus.resolved: 'resolved',
  ReportStatus.rejected: 'rejected',
  ReportStatus.dismissed: 'dismissed',
};
