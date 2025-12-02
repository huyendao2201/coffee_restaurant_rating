import 'package:freezed_annotation/freezed_annotation.dart';
import '../../shared/enums/report_type.dart';

part 'report_entity.freezed.dart';
part 'report_entity.g.dart';

/// Report entity
@freezed
class ReportEntity with _$ReportEntity {
  const factory ReportEntity({
    required String id,
    required ReportType type,
    required String placeId,
    String? reviewId,
    required String userId,
    required String message,
    required DateTime createdAt,
    @Default(ReportStatus.pending) ReportStatus status,
  }) = _ReportEntity;

  factory ReportEntity.fromJson(Map<String, dynamic> json) =>
      _$ReportEntityFromJson(json);
}
