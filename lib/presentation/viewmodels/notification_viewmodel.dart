import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/services/notification_service.dart';
import '../../data/providers/repository_providers.dart';
import '../../shared/constants/firestore_constants.dart';
import 'auth_viewmodel.dart';

/// Notification state
class NotificationState {
  final bool isEnabled;
  final String? fcmToken;
  final List<String> subscribedPlaces;
  final bool isInitialized;

  const NotificationState({
    this.isEnabled = true,
    this.fcmToken,
    this.subscribedPlaces = const [],
    this.isInitialized = false,
  });

  NotificationState copyWith({
    bool? isEnabled,
    String? fcmToken,
    List<String>? subscribedPlaces,
    bool? isInitialized,
  }) {
    return NotificationState(
      isEnabled: isEnabled ?? this.isEnabled,
      fcmToken: fcmToken ?? this.fcmToken,
      subscribedPlaces: subscribedPlaces ?? this.subscribedPlaces,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

/// Notification ViewModel
/// Handles FCM token management and notification preferences
class NotificationViewModel extends StateNotifier<NotificationState> {
  final Ref _ref;

  NotificationViewModel(this._ref) : super(const NotificationState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Get FCM token
      final token = await notificationService.getToken();
      if (token != null) {
        state = state.copyWith(fcmToken: token);
        await _saveTokenToFirestore(token);
        debugPrint('🔔 FCM Token saved for user');
      }

      // Subscribe to user's places (for owners)
      await _subscribeToUserPlaces();

      state = state.copyWith(isInitialized: true);
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  /// Save FCM token to Firestore for this user
  /// This token is used by Cloud Functions to send push notifications
  Future<void> _saveTokenToFirestore(String token) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      debugPrint('🔔 No user logged in, skipping token save');
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection(FirestoreConstants.users)
          .doc(user.id)
          .set({
            'fcmToken': token,
            'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
      
      debugPrint('🔔 FCM Token saved to Firestore for user: ${user.id}');
    } catch (e) {
      debugPrint('Error saving FCM token: $e');
    }
  }

  /// Update FCM token (call when token refreshes)
  Future<void> updateToken() async {
    final token = await notificationService.getToken();
    if (token != null && token != state.fcmToken) {
      state = state.copyWith(fcmToken: token);
      await _saveTokenToFirestore(token);
    }
  }

  /// Subscribe to notifications for user's places (for owners)
  Future<void> _subscribeToUserPlaces() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;

    try {
      final placeRepo = _ref.read(placeRepositoryProvider);
      final result = await placeRepo.getPlacesByOwner(user.id);

      result.fold(
        (failure) {},
        (places) async {
          final placeIds = <String>[];
          for (final place in places) {
            // Subscribe to FCM topic for this place
            await notificationService.subscribeToPlaceReviews(place.id);
            placeIds.add(place.id);
          }
          state = state.copyWith(subscribedPlaces: placeIds);
          debugPrint('🔔 Subscribed to ${placeIds.length} places');
        },
      );
    } catch (e) {
      debugPrint('Error subscribing to places: $e');
    }
  }

  /// Subscribe to a specific place's reviews (when user creates a new place)
  Future<void> subscribeToPlace(String placeId) async {
    await notificationService.subscribeToPlaceReviews(placeId);
    state = state.copyWith(
      subscribedPlaces: [...state.subscribedPlaces, placeId],
    );
    debugPrint('🔔 Subscribed to place: $placeId');
  }

  /// Unsubscribe from a place's reviews
  Future<void> unsubscribeFromPlace(String placeId) async {
    await notificationService.unsubscribeFromPlaceReviews(placeId);
    state = state.copyWith(
      subscribedPlaces: state.subscribedPlaces.where((id) => id != placeId).toList(),
    );
  }

  /// Toggle notifications on/off
  void toggleNotifications(bool enabled) {
    state = state.copyWith(isEnabled: enabled);
    // TODO: Could also update user preferences in Firestore
  }

  /// Clear FCM token when user logs out
  Future<void> clearToken() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection(FirestoreConstants.users)
          .doc(user.id)
          .update({'fcmToken': FieldValue.delete()});
      
      state = state.copyWith(fcmToken: null, subscribedPlaces: []);
      debugPrint('🔔 FCM Token cleared');
    } catch (e) {
      debugPrint('Error clearing FCM token: $e');
    }
  }
}

/// Notification ViewModel Provider
final notificationViewModelProvider =
    StateNotifierProvider<NotificationViewModel, NotificationState>((ref) {
  // Re-initialize when user changes
  ref.watch(currentUserProvider);
  return NotificationViewModel(ref);
});
