import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import '../../shared/enums/notification_type.dart';

/// Notification Service for handling push notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Request permission
    await _requestPermission();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background message tap
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Check if app was opened from notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }

    _isInitialized = true;
    debugPrint('🔔 NotificationService initialized');
  }

  /// Request notification permission
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('🔔 Notification permission: ${settings.authorizationStatus}');
  }

  /// Initialize local notifications with multiple channels
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create all notification channels for Android
    if (Platform.isAndroid) {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidPlugin != null) {
        // Reviews channel
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            'reviews_channel',
            'Đánh giá',
            description: 'Thông báo về đánh giá mới và phản hồi',
            importance: Importance.high,
          ),
        );

        // Places channel
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            'places_channel',
            'Quán của bạn',
            description: 'Thông báo về trạng thái quán',
            importance: Importance.high,
          ),
        );

        // Reports channel
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            'reports_channel',
            'Báo cáo',
            description: 'Thông báo về báo cáo',
            importance: Importance.defaultImportance,
          ),
        );

        // System channel
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            'system_channel',
            'Hệ thống',
            description: 'Thông báo hệ thống',
            importance: Importance.defaultImportance,
          ),
        );

        // Favorites channel
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            'favorites_channel',
            'Yêu thích',
            description: 'Cập nhật từ quán yêu thích',
            importance: Importance.low,
          ),
        );

        // General channel
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            'general_channel',
            'Chung',
            description: 'Thông báo chung',
            importance: Importance.defaultImportance,
          ),
        );
      }
    }
  }

  /// Handle foreground message
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('🔔 Foreground message: ${message.notification?.title}');

    final notification = message.notification;
    if (notification != null) {
      showLocalNotification(
        title: notification.title ?? 'Thông báo',
        body: notification.body ?? '',
        payload: jsonEncode(message.data),
      );
    }
  }

  /// Handle message opened app
  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('🔔 Message opened app: ${message.data}');
    // Navigate to specific screen based on message data
    _navigateFromNotification(message.data);
  }

  /// Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    debugPrint('🔔 Notification tapped: ${response.payload}');
    if (response.payload != null) {
      try {
        final data = jsonDecode(response.payload!) as Map<String, dynamic>;
        _navigateFromNotification(data);
      } catch (e) {
        debugPrint('Error parsing notification payload: $e');
      }
    }
  }

  /// Navigate from notification data
  void _navigateFromNotification(Map<String, dynamic> data) {
    final typeStr = data['type'] as String?;
    final type = NotificationType.fromString(typeStr);
    
    // Always call the callback to let the app handle navigation
    onNotificationTap?.call(data);
    
    debugPrint('🔔 Navigate from notification: type=$type, data=$data');
  }

  /// Callback for notification tap
  Function(Map<String, dynamic>)? onNotificationTap;

  /// Show local notification with type-specific channel
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    NotificationType type = NotificationType.other,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      type.channelId,
      type.displayName,
      channelDescription: 'Thông báo ${type.displayName.toLowerCase()}',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: type.color,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Show notification for new review
  Future<void> showNewReviewNotification({
    required String placeName,
    required String reviewerName,
    required double rating,
    required String placeId,
    String? reviewId,
  }) async {
    await showLocalNotification(
      title: 'Đánh giá mới cho $placeName',
      body: '$reviewerName đã đánh giá ${rating.toStringAsFixed(1)} ⭐',
      type: NotificationType.newReview,
      payload: jsonEncode({
        'type': 'new_review',
        'placeId': placeId,
        'reviewId': reviewId,
      }),
    );
  }

  /// Show notification for review reply
  Future<void> showReviewReplyNotification({
    required String placeName,
    required String placeId,
    String? reviewId,
  }) async {
    await showLocalNotification(
      title: 'Phản hồi từ $placeName',
      body: 'Chủ quán đã trả lời đánh giá của bạn',
      type: NotificationType.reviewReply,
      payload: jsonEncode({
        'type': 'review_reply',
        'placeId': placeId,
        'reviewId': reviewId,
      }),
    );
  }

  /// Show notification for place approved
  Future<void> showPlaceApprovedNotification({
    required String placeName,
    required String placeId,
  }) async {
    await showLocalNotification(
      title: 'Quán đã được duyệt! 🎉',
      body: '$placeName đã được phê duyệt và hiển thị trên ứng dụng',
      type: NotificationType.placeApproved,
      payload: jsonEncode({
        'type': 'place_approved',
        'placeId': placeId,
      }),
    );
  }

  /// Show notification for place rejected
  Future<void> showPlaceRejectedNotification({
    required String placeName,
    required String placeId,
    String? reason,
  }) async {
    await showLocalNotification(
      title: 'Quán chưa được duyệt',
      body: reason ?? '$placeName cần chỉnh sửa thêm thông tin',
      type: NotificationType.placeRejected,
      payload: jsonEncode({
        'type': 'place_rejected',
        'placeId': placeId,
      }),
    );
  }

  /// Show notification for report resolved
  Future<void> showReportResolvedNotification({
    required String reportId,
    required String message,
  }) async {
    await showLocalNotification(
      title: 'Báo cáo đã được xử lý',
      body: message,
      type: NotificationType.reportResolved,
      payload: jsonEncode({
        'type': 'report_resolved',
        'reportId': reportId,
      }),
    );
  }

  /// Show system announcement
  Future<void> showSystemAnnouncement({
    required String title,
    required String body,
  }) async {
    await showLocalNotification(
      title: title,
      body: body,
      type: NotificationType.systemAnnouncement,
      payload: jsonEncode({
        'type': 'system_announcement',
      }),
    );
  }

  /// Show welcome notification for new users
  Future<void> showWelcomeNotification({
    required String userName,
  }) async {
    await showLocalNotification(
      title: 'Chào mừng $userName! 🎉',
      body: 'Khám phá các quán cà phê và nhà hàng tuyệt vời xung quanh bạn',
      type: NotificationType.welcomeMessage,
      payload: jsonEncode({
        'type': 'welcome_message',
      }),
    );
  }

  /// Get FCM token
  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();
      debugPrint('🔔 FCM Token: $token');
      return token;
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      debugPrint('🔔 Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic: $e');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('🔔 Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic: $e');
    }
  }

  /// Subscribe to place reviews (for owners)
  Future<void> subscribeToPlaceReviews(String placeId) async {
    await subscribeToTopic('place_$placeId');
  }

  /// Unsubscribe from place reviews
  Future<void> unsubscribeFromPlaceReviews(String placeId) async {
    await unsubscribeFromTopic('place_$placeId');
  }
}

/// Global notification service instance
final notificationService = NotificationService();
