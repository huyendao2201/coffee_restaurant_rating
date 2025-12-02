import 'package:flutter/material.dart';

/// Notification types for the app
enum NotificationType {
  // Review related
  newReview,           // Owner: có đánh giá mới cho quán
  reviewReply,         // User: owner đã trả lời đánh giá
  
  // Place related
  placeApproved,       // Owner: quán đã được duyệt
  placeRejected,       // Owner: quán bị từ chối
  placeFeatured,       // Owner: quán được đề xuất
  
  // Report related
  reportResolved,      // User: báo cáo đã được xử lý
  reportReceived,      // Admin: có báo cáo mới
  
  // System
  systemAnnouncement,  // All: thông báo hệ thống
  welcomeMessage,      // New user: chào mừng
  
  // Favorites
  favoritePlaceUpdate, // User: quán yêu thích có cập nhật
  
  // Other
  other;

  String get displayName {
    switch (this) {
      case NotificationType.newReview:
        return 'Đánh giá mới';
      case NotificationType.reviewReply:
        return 'Phản hồi đánh giá';
      case NotificationType.placeApproved:
        return 'Quán được duyệt';
      case NotificationType.placeRejected:
        return 'Quán bị từ chối';
      case NotificationType.placeFeatured:
        return 'Quán được đề xuất';
      case NotificationType.reportResolved:
        return 'Báo cáo đã xử lý';
      case NotificationType.reportReceived:
        return 'Báo cáo mới';
      case NotificationType.systemAnnouncement:
        return 'Thông báo hệ thống';
      case NotificationType.welcomeMessage:
        return 'Chào mừng';
      case NotificationType.favoritePlaceUpdate:
        return 'Cập nhật quán yêu thích';
      case NotificationType.other:
        return 'Thông báo';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.newReview:
        return Icons.rate_review;
      case NotificationType.reviewReply:
        return Icons.reply;
      case NotificationType.placeApproved:
        return Icons.check_circle;
      case NotificationType.placeRejected:
        return Icons.cancel;
      case NotificationType.placeFeatured:
        return Icons.star;
      case NotificationType.reportResolved:
        return Icons.task_alt;
      case NotificationType.reportReceived:
        return Icons.report;
      case NotificationType.systemAnnouncement:
        return Icons.campaign;
      case NotificationType.welcomeMessage:
        return Icons.celebration;
      case NotificationType.favoritePlaceUpdate:
        return Icons.favorite;
      case NotificationType.other:
        return Icons.notifications;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.newReview:
        return Colors.blue;
      case NotificationType.reviewReply:
        return Colors.teal;
      case NotificationType.placeApproved:
        return Colors.green;
      case NotificationType.placeRejected:
        return Colors.red;
      case NotificationType.placeFeatured:
        return Colors.amber;
      case NotificationType.reportResolved:
        return Colors.green;
      case NotificationType.reportReceived:
        return Colors.orange;
      case NotificationType.systemAnnouncement:
        return Colors.purple;
      case NotificationType.welcomeMessage:
        return Colors.pink;
      case NotificationType.favoritePlaceUpdate:
        return Colors.red;
      case NotificationType.other:
        return Colors.grey;
    }
  }

  /// Get Android notification channel ID
  String get channelId {
    switch (this) {
      case NotificationType.newReview:
      case NotificationType.reviewReply:
        return 'reviews_channel';
      case NotificationType.placeApproved:
      case NotificationType.placeRejected:
      case NotificationType.placeFeatured:
        return 'places_channel';
      case NotificationType.reportResolved:
      case NotificationType.reportReceived:
        return 'reports_channel';
      case NotificationType.systemAnnouncement:
      case NotificationType.welcomeMessage:
        return 'system_channel';
      case NotificationType.favoritePlaceUpdate:
        return 'favorites_channel';
      case NotificationType.other:
        return 'general_channel';
    }
  }

  static NotificationType fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'newreview':
      case 'new_review':
        return NotificationType.newReview;
      case 'reviewreply':
      case 'review_reply':
        return NotificationType.reviewReply;
      case 'placeapproved':
      case 'place_approved':
        return NotificationType.placeApproved;
      case 'placerejected':
      case 'place_rejected':
        return NotificationType.placeRejected;
      case 'placefeatured':
      case 'place_featured':
        return NotificationType.placeFeatured;
      case 'reportresolved':
      case 'report_resolved':
        return NotificationType.reportResolved;
      case 'reportreceived':
      case 'report_received':
        return NotificationType.reportReceived;
      case 'systemannouncement':
      case 'system_announcement':
        return NotificationType.systemAnnouncement;
      case 'welcomemessage':
      case 'welcome_message':
        return NotificationType.welcomeMessage;
      case 'favoriteplaceupdate':
      case 'favorite_place_update':
        return NotificationType.favoritePlaceUpdate;
      default:
        return NotificationType.other;
    }
  }
}
