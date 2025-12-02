import 'package:dartz/dartz.dart';
import '../../shared/exceptions/app_exception.dart';
import '../../shared/enums/report_type.dart';
import '../entities/report_entity.dart';

/// Abstract report repository
abstract class ReportRepository {
  /// Get all reports (admin only)
  Future<Either<AppException, List<ReportEntity>>> getReports({
    int limit = 20,
    String? lastDocId,
    ReportStatus? status,
  });

  /// Get reports by place
  Future<Either<AppException, List<ReportEntity>>> getReportsByPlace(
    String placeId,
  );

  /// Create new report
  Future<Either<AppException, ReportEntity>> createReport(ReportEntity report);

  /// Update report status (admin only)
  Future<Either<AppException, void>> updateReportStatus(
    String reportId,
    ReportStatus status,
  );
}
