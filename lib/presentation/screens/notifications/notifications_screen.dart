import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/common/app_loading.dart';

/// Notification model
class NotificationItem {
  final String id;
  final String type; // new_review, owner_reply, place_approved
  final String title;
  final String body;
  final String? placeId;
  final String? reviewId;
  final DateTime createdAt;
  final bool isRead;

  NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.placeId,
    this.reviewId,
    required this.createdAt,
    this.isRead = false,
  });

  factory NotificationItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationItem(
      id: doc.id,
      type: data['type'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      placeId: data['placeId'],
      reviewId: data['reviewId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
    );
  }
}

/// Notifications provider
final notificationsProvider = StreamProvider<List<NotificationItem>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('notifications')
      .where('userId', isEqualTo: user.id)
      .limit(50)
      .snapshots()
      .map((snapshot) {
        final notifications = snapshot.docs
            .map((doc) => NotificationItem.fromFirestore(doc))
            .toList();
        // Sắp xếp phía client để tránh cần composite index
        notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return notifications;
      });
});

/// Unread notifications count provider
final unreadNotificationsCountProvider = StreamProvider<int>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(0);

  // Chỉ dùng 1 where để tránh cần composite index
  // Lọc isRead phía client
  return FirebaseFirestore.instance
      .collection('notifications')
      .where('userId', isEqualTo: user.id)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .where((doc) => (doc.data()['isRead'] ?? false) == false)
          .length);
});

/// Notifications screen
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Thông báo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (user != null)
            TextButton(
              onPressed: () => _markAllAsRead(user.id),
              child: const Text('Đọc tất cả'),
            ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return _buildEmptyState();
          }
          return _buildNotificationsList(context, ref, notifications);
        },
        loading: () => const AppLoading(),
        error: (error, _) => Center(
          child: Text('Lỗi: $error'),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Chưa có thông báo',
              style: AppTextStyles.h4,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Bạn sẽ nhận được thông báo khi có đánh giá mới hoặc phản hồi từ chủ quán',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsList(
    BuildContext context,
    WidgetRef ref,
    List<NotificationItem> notifications,
  ) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(notificationsProvider),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return _NotificationTile(
            notification: notification,
            onTap: () => _onNotificationTap(context, notification),
          );
        },
      ),
    );
  }

  void _onNotificationTap(BuildContext context, NotificationItem notification) {
    // Mark as read
    _markAsRead(notification.id);

    // Navigate based on type
    if (notification.placeId != null) {
      context.push('/place/${notification.placeId}');
    }
  }

  Future<void> _markAsRead(String notificationId) async {
    try {
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<void> _markAllAsRead(String userId) async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      // Chỉ dùng 1 where để tránh cần composite index
      final snapshot = await FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .get();

      // Lọc isRead == false phía client
      final unreadDocs = snapshot.docs.where(
        (doc) => (doc.data()['isRead'] ?? false) == false,
      );

      for (final doc in unreadDocs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationItem notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      tileColor: notification.isRead ? null : AppColors.primary.withValues(alpha: 0.05),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: _getIconColor().withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          _getIcon(),
          color: _getIconColor(),
          size: 24,
        ),
      ),
      title: Text(
        notification.title,
        style: AppTextStyles.bodyMedium.copyWith(
          fontWeight: notification.isRead ? FontWeight.normal : FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notification.body,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            timeago.format(notification.createdAt, locale: 'vi'),
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
      trailing: !notification.isRead
          ? Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            )
          : null,
      isThreeLine: true,
    );
  }

  IconData _getIcon() {
    switch (notification.type) {
      case 'new_review':
        return Icons.rate_review;
      case 'owner_reply':
        return Icons.reply;
      case 'place_approved':
        return Icons.check_circle;
      default:
        return Icons.notifications;
    }
  }

  Color _getIconColor() {
    switch (notification.type) {
      case 'new_review':
        return AppColors.warning;
      case 'owner_reply':
        return AppColors.primary;
      case 'place_approved':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }
}
