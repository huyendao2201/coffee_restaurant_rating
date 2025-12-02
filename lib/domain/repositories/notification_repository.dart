import 'package:dartz/dartz.dart';
import '../../shared/exceptions/app_exception.dart';
import '../entities/notification_entity.dart';

/// Abstract repository for notifications
abstract class NotificationRepository {
  /// Get all notifications for a user
  Future<Either<AppException, List<NotificationEntity>>> getNotifications({
    required String userId,
    int limit = 20,
    String? lastDocId,
  });

  /// Get unread notifications count
  Future<Either<AppException, int>> getUnreadCount(String userId);

  /// Get a single notification by ID
  Future<Either<AppException, NotificationEntity>> getNotificationById(String id);

  /// Create a new notification
  Future<Either<AppException, NotificationEntity>> createNotification(
    NotificationEntity notification,
  );

  /// Mark notification as read
  Future<Either<AppException, void>> markAsRead(String notificationId);

  /// Mark all notifications as read for a user
  Future<Either<AppException, void>> markAllAsRead(String userId);

  /// Delete a notification
  Future<Either<AppException, void>> deleteNotification(String notificationId);

  /// Delete all notifications for a user
  Future<Either<AppException, void>> deleteAllNotifications(String userId);

  /// Stream of unread count for real-time updates
  Stream<int> watchUnreadCount(String userId);

  /// Stream of notifications for real-time updates
  Stream<List<NotificationEntity>> watchNotifications(String userId);
}
