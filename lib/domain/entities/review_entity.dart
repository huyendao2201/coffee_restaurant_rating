import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_entity.freezed.dart';
part 'review_entity.g.dart';

/// Review entity
@freezed
class ReviewEntity with _$ReviewEntity {
  const factory ReviewEntity({
    required String id,
    required String placeId,
    required String userId,
    required double rating,
    required String comment,
    @Default([]) List<String> images,
    required DateTime createdAt,
    String? ownerReply,
    DateTime? ownerReplyAt,
    // Populated fields
    String? userName,
    String? userAvatar,
  }) = _ReviewEntity;

  factory ReviewEntity.fromJson(Map<String, dynamic> json) =>
      _$ReviewEntityFromJson(json);
}
