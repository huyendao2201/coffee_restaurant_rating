import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../repositories/notification_repository_impl.dart';

// ==================== REPOSITORY PROVIDER ====================

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepositoryImpl();
});

// ==================== STATE ====================

class NotificationState {
  final List<NotificationEntity> notifications;
  final int unreadCount;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final String? lastDocId;

  const NotificationState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
    this.lastDocId,
  });

  NotificationState copyWith({
    List<NotificationEntity>? notifications,
    int? unreadCount,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    String? lastDocId,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      lastDocId: lastDocId ?? this.lastDocId,
    );
  }
}

// ==================== VIEW MODEL ====================

class NotificationViewModel extends StateNotifier<NotificationState> {
  final NotificationRepository _repository;
  final String? _userId;

  NotificationViewModel(this._repository, this._userId)
      : super(const NotificationState());

  /// Load notifications
  Future<void> loadNotifications({bool refresh = false}) async {
    final userId = _userId;
    if (userId == null) return;

    if (refresh) {
      state = state.copyWith(
        isLoading: true,
        error: null,
        lastDocId: null,
        hasMore: true,
      );
    } else {
      state = state.copyWith(isLoading: true, error: null);
    }

    final result = await _repository.getNotifications(
      userId: userId,
      limit: 20,
    );

    result.fold(
      (error) => state = state.copyWith(
        isLoading: false,
        error: error.message,
      ),
      (notifications) {
        state = state.copyWith(
          notifications: notifications,
          isLoading: false,
          hasMore: notifications.length >= 20,
          lastDocId: notifications.isNotEmpty ? notifications.last.id : null,
        );
        _updateUnreadCount();
      },
    );
  }

  /// Load more notifications (pagination)
  Future<void> loadMore() async {
    final userId = _userId;
    if (userId == null || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);

    final result = await _repository.getNotifications(
      userId: userId,
      limit: 20,
      lastDocId: state.lastDocId,
    );

    result.fold(
      (error) => state = state.copyWith(isLoadingMore: false),
      (notifications) {
        state = state.copyWith(
          notifications: [...state.notifications, ...notifications],
          isLoadingMore: false,
          hasMore: notifications.length >= 20,
          lastDocId: notifications.isNotEmpty ? notifications.last.id : state.lastDocId,
        );
      },
    );
  }

  /// Update unread count
  Future<void> _updateUnreadCount() async {
    final userId = _userId;
    if (userId == null) return;

    final result = await _repository.getUnreadCount(userId);
    result.fold(
      (_) {},
      (count) => state = state.copyWith(unreadCount: count),
    );
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    final result = await _repository.markAsRead(notificationId);
    result.fold(
      (_) {},
      (_) {
        final updated = state.notifications.map((n) {
          if (n.id == notificationId) {
            return NotificationEntity(
              id: n.id,
              userId: n.userId,
              title: n.title,
              body: n.body,
              type: n.type,
              placeId: n.placeId,
              placeName: n.placeName,
              reviewId: n.reviewId,
              reportId: n.reportId,
              imageUrl: n.imageUrl,
              data: n.data,
              isRead: true,
              createdAt: n.createdAt,
            );
          }
          return n;
        }).toList();

        state = state.copyWith(
          notifications: updated,
          unreadCount: state.unreadCount > 0 ? state.unreadCount - 1 : 0,
        );
      },
    );
  }

  /// Mark all as read
  Future<void> markAllAsRead() async {
    final userId = _userId;
    if (userId == null) return;

    final result = await _repository.markAllAsRead(userId);
    result.fold(
      (_) {},
      (_) {
        final updated = state.notifications.map((n) {
          return NotificationEntity(
            id: n.id,
            userId: n.userId,
            title: n.title,
            body: n.body,
            type: n.type,
            placeId: n.placeId,
            placeName: n.placeName,
            reviewId: n.reviewId,
            reportId: n.reportId,
            imageUrl: n.imageUrl,
            data: n.data,
            isRead: true,
            createdAt: n.createdAt,
          );
        }).toList();

        state = state.copyWith(
          notifications: updated,
          unreadCount: 0,
        );
      },
    );
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    final result = await _repository.deleteNotification(notificationId);
    result.fold(
      (_) {},
      (_) {
        final notification = state.notifications.firstWhere(
          (n) => n.id == notificationId,
          orElse: () => throw Exception('Not found'),
        );
        
        final updated = state.notifications.where((n) => n.id != notificationId).toList();
        state = state.copyWith(
          notifications: updated,
          unreadCount: !notification.isRead && state.unreadCount > 0
              ? state.unreadCount - 1
              : state.unreadCount,
        );
      },
    );
  }

  /// Delete all notifications
  Future<void> deleteAllNotifications() async {
    final userId = _userId;
    if (userId == null) return;

    final result = await _repository.deleteAllNotifications(userId);
    result.fold(
      (_) {},
      (_) {
        state = state.copyWith(
          notifications: [],
          unreadCount: 0,
        );
      },
    );
  }

  /// Refresh unread count (for badge)
  Future<void> refreshUnreadCount() async {
    await _updateUnreadCount();
  }
}

// ==================== PROVIDERS ====================

/// Current user ID provider
final _currentUserIdProvider = Provider<String?>((ref) {
  return FirebaseAuth.instance.currentUser?.uid;
});

/// Notification ViewModel Provider
final notificationViewModelProvider =
    StateNotifierProvider<NotificationViewModel, NotificationState>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  final userId = ref.watch(_currentUserIdProvider);
  return NotificationViewModel(repository, userId);
});

/// Unread count provider (for badge)
final unreadNotificationCountProvider = StreamProvider<int>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  final userId = ref.watch(_currentUserIdProvider);
  
  if (userId == null) {
    return Stream.value(0);
  }
  
  return repository.watchUnreadCount(userId);
});

/// Real-time notifications stream
final notificationsStreamProvider = StreamProvider<List<NotificationEntity>>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  final userId = ref.watch(_currentUserIdProvider);
  
  if (userId == null) {
    return Stream.value([]);
  }
  
  return repository.watchNotifications(userId);
});
