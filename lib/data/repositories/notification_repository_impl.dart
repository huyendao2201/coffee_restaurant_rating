import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../shared/exceptions/app_exception.dart';
import '../../shared/enums/notification_type.dart';

/// Implementation of NotificationRepository using Firestore
class NotificationRepositoryImpl implements NotificationRepository {
  final FirebaseFirestore _firestore;

  NotificationRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('notifications');

  @override
  Future<Either<AppException, List<NotificationEntity>>> getNotifications({
    required String userId,
    int limit = 20,
    String? lastDocId,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _collection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastDocId != null) {
        final lastDoc = await _collection.doc(lastDocId).get();
        if (lastDoc.exists) {
          query = query.startAfterDocument(lastDoc);
        }
      }

      final snapshot = await query.get();
      final notifications = snapshot.docs.map((doc) {
        return _mapDocToEntity(doc);
      }).toList();

      return Right(notifications);
    } on FirebaseException catch (e) {
      return Left(FirestoreException(
        message: e.message ?? 'Lỗi khi lấy thông báo',
        code: e.code,
      ));
    } catch (e) {
      return Left(FirestoreException(message: 'Lỗi không xác định: $e'));
    }
  }

  @override
  Future<Either<AppException, int>> getUnreadCount(String userId) async {
    try {
      final snapshot = await _collection
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .count()
          .get();

      return Right(snapshot.count ?? 0);
    } on FirebaseException catch (e) {
      return Left(FirestoreException(
        message: e.message ?? 'Lỗi khi đếm thông báo',
        code: e.code,
      ));
    } catch (e) {
      return Left(FirestoreException(message: 'Lỗi không xác định: $e'));
    }
  }

  @override
  Future<Either<AppException, NotificationEntity>> getNotificationById(
    String id,
  ) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) {
        return Left(FirestoreException(message: 'Không tìm thấy thông báo'));
      }

      return Right(_mapDocToEntity(doc));
    } on FirebaseException catch (e) {
      return Left(FirestoreException(
        message: e.message ?? 'Lỗi khi lấy thông báo',
        code: e.code,
      ));
    } catch (e) {
      return Left(FirestoreException(message: 'Lỗi không xác định: $e'));
    }
  }

  @override
  Future<Either<AppException, NotificationEntity>> createNotification(
    NotificationEntity notification,
  ) async {
    try {
      final docRef = _collection.doc();
      final data = _entityToMap(notification.copyWith(id: docRef.id));

      await docRef.set(data);

      return Right(notification.copyWith(id: docRef.id));
    } on FirebaseException catch (e) {
      return Left(FirestoreException(
        message: e.message ?? 'Lỗi khi tạo thông báo',
        code: e.code,
      ));
    } catch (e) {
      return Left(FirestoreException(message: 'Lỗi không xác định: $e'));
    }
  }

  @override
  Future<Either<AppException, void>> markAsRead(String notificationId) async {
    try {
      await _collection.doc(notificationId).update({'isRead': true});
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(FirestoreException(
        message: e.message ?? 'Lỗi khi đánh dấu đã đọc',
        code: e.code,
      ));
    } catch (e) {
      return Left(FirestoreException(message: 'Lỗi không xác định: $e'));
    }
  }

  @override
  Future<Either<AppException, void>> markAllAsRead(String userId) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _collection
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(FirestoreException(
        message: e.message ?? 'Lỗi khi đánh dấu tất cả đã đọc',
        code: e.code,
      ));
    } catch (e) {
      return Left(FirestoreException(message: 'Lỗi không xác định: $e'));
    }
  }

  @override
  Future<Either<AppException, void>> deleteNotification(
    String notificationId,
  ) async {
    try {
      await _collection.doc(notificationId).delete();
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(FirestoreException(
        message: e.message ?? 'Lỗi khi xóa thông báo',
        code: e.code,
      ));
    } catch (e) {
      return Left(FirestoreException(message: 'Lỗi không xác định: $e'));
    }
  }

  @override
  Future<Either<AppException, void>> deleteAllNotifications(
    String userId,
  ) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _collection
          .where('userId', isEqualTo: userId)
          .get();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(FirestoreException(
        message: e.message ?? 'Lỗi khi xóa tất cả thông báo',
        code: e.code,
      ));
    } catch (e) {
      return Left(FirestoreException(message: 'Lỗi không xác định: $e'));
    }
  }

  @override
  Stream<int> watchUnreadCount(String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  @override
  Stream<List<NotificationEntity>> watchNotifications(String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => _mapDocToEntity(doc)).toList();
    });
  }

  /// Map Firestore document to NotificationEntity
  NotificationEntity _mapDocToEntity(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return NotificationEntity(
      id: doc.id,
      userId: data['userId'] as String,
      title: data['title'] as String,
      body: data['body'] as String,
      type: NotificationType.fromString(data['type'] as String?),
      placeId: data['placeId'] as String?,
      placeName: data['placeName'] as String?,
      reviewId: data['reviewId'] as String?,
      reportId: data['reportId'] as String?,
      imageUrl: data['imageUrl'] as String?,
      data: data['data'] as Map<String, dynamic>?,
      isRead: data['isRead'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Map NotificationEntity to Firestore data
  Map<String, dynamic> _entityToMap(NotificationEntity entity) {
    return {
      'userId': entity.userId,
      'title': entity.title,
      'body': entity.body,
      'type': entity.type.name,
      'placeId': entity.placeId,
      'placeName': entity.placeName,
      'reviewId': entity.reviewId,
      'reportId': entity.reportId,
      'imageUrl': entity.imageUrl,
      'data': entity.data,
      'isRead': entity.isRead,
      'createdAt': Timestamp.fromDate(entity.createdAt),
    };
  }
}
