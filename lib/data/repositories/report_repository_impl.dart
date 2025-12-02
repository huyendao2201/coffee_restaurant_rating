import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/report_entity.dart';
import '../../domain/repositories/report_repository.dart';
import '../../shared/enums/report_type.dart';
import '../../shared/exceptions/app_exception.dart';
import '../services/firestore_service.dart';

/// Report repository implementation
class ReportRepositoryImpl implements ReportRepository {
  final FirestoreService _firestoreService;
  static const String _collection = 'reports';

  ReportRepositoryImpl({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  @override
  Future<Either<AppException, List<ReportEntity>>> getReports({
    int limit = 20,
    String? lastDocId,
    ReportStatus? status,
  }) async {
    try {
      // Build filters
      final filters = <QueryFilter>[];
      if (status != null) {
        filters.add(QueryFilter(
          field: 'status',
          operator: FilterOperator.isEqualTo,
          value: status.name,
        ));
      }

      // Get last document for pagination
      DocumentSnapshot? startAfter;
      if (lastDocId != null) {
        final lastDoc = await _firestoreService.getDocument(_collection, lastDocId);
        if (lastDoc.exists) {
          startAfter = lastDoc;
        }
      }

      final snapshot = await _firestoreService.getDocuments(
        _collection,
        filters: filters.isNotEmpty ? filters : null,
        orderBy: 'createdAt',
        descending: true,
        limit: limit,
        startAfter: startAfter,
      );

      final reports = snapshot.docs.map(_mapDocToReport).toList();
      return Right(reports);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error getting reports: $e');
      return Left(FirestoreException(
        message: 'Không thể tải danh sách báo cáo',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, List<ReportEntity>>> getReportsByPlace(
    String placeId,
  ) async {
    try {
      final snapshot = await _firestoreService.getDocuments(
        _collection,
        filters: [
          QueryFilter(
            field: 'placeId',
            operator: FilterOperator.isEqualTo,
            value: placeId,
          ),
        ],
        orderBy: 'createdAt',
        descending: true,
      );

      final reports = snapshot.docs.map(_mapDocToReport).toList();
      return Right(reports);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error getting reports by place: $e');
      return Left(FirestoreException(
        message: 'Không thể tải báo cáo của quán',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, ReportEntity>> createReport(
    ReportEntity report,
  ) async {
    try {
      final data = {
        'type': report.type.name,
        'placeId': report.placeId,
        'reviewId': report.reviewId,
        'userId': report.userId,
        'message': report.message,
        'status': ReportStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestoreService.createDocument(_collection, data);
      
      // Get the created document
      final doc = await docRef.get();
      final createdReport = _mapDocToReport(doc);
      
      return Right(createdReport);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error creating report: $e');
      return Left(FirestoreException(
        message: 'Không thể gửi báo cáo',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> updateReportStatus(
    String reportId,
    ReportStatus status,
  ) async {
    try {
      await _firestoreService.updateDocument(
        _collection,
        reportId,
        {
          'status': status.name,
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error updating report status: $e');
      return Left(FirestoreException(
        message: 'Không thể cập nhật trạng thái báo cáo',
        originalError: e,
      ));
    }
  }

  /// Map Firestore document to ReportEntity
  ReportEntity _mapDocToReport(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ReportEntity(
      id: doc.id,
      type: ReportType.fromString(data['type'] as String?),
      placeId: data['placeId'] as String? ?? '',
      reviewId: data['reviewId'] as String?,
      userId: data['userId'] as String? ?? '',
      message: data['message'] as String? ?? '',
      status: ReportStatus.fromString(data['status'] as String?),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
