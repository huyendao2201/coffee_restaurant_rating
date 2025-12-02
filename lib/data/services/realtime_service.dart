import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../shared/constants/firestore_constants.dart';
import '../../domain/entities/place_entity.dart';
import '../../domain/entities/review_entity.dart';
import '../../shared/enums/place_category.dart';

/// Real-time service for Firestore streams
class RealtimeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== PLACES ====================

  /// Stream of approved places
  Stream<List<PlaceEntity>> watchApprovedPlaces({
    PlaceCategory? category,
    int limit = 50,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(FirestoreConstants.places)
        .where(FirestoreConstants.placeIsApproved, isEqualTo: true);

    if (category != null) {
      query = query.where(FirestoreConstants.placeCategory, isEqualTo: category.name);
    }

    query = query.limit(limit);

    return query.snapshots().map((snapshot) {
      final places = snapshot.docs.map(_mapDocToPlace).toList();
      // Sort by createdAt locally
      places.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return places;
    });
  }

  /// Stream of a single place
  Stream<PlaceEntity?> watchPlace(String placeId) {
    return _firestore
        .collection(FirestoreConstants.places)
        .doc(placeId)
        .snapshots()
        .map((doc) => doc.exists ? _mapDocToPlace(doc) : null);
  }

  /// Stream of places by owner
  Stream<List<PlaceEntity>> watchPlacesByOwner(String ownerId) {
    return _firestore
        .collection(FirestoreConstants.places)
        .where(FirestoreConstants.placeOwnerId, isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
      final places = snapshot.docs.map(_mapDocToPlace).toList();
      places.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return places;
    });
  }

  /// Stream of pending places (for admin)
  Stream<List<PlaceEntity>> watchPendingPlaces() {
    return _firestore
        .collection(FirestoreConstants.places)
        .where(FirestoreConstants.placeIsApproved, isEqualTo: false)
        .snapshots()
        .map((snapshot) {
      final places = snapshot.docs.map(_mapDocToPlace).toList();
      places.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return places;
    });
  }

  /// Stream of all places (for admin - includes both approved and pending)
  Stream<List<PlaceEntity>> watchAllPlaces() {
    return _firestore
        .collection(FirestoreConstants.places)
        .snapshots()
        .map((snapshot) {
      final places = snapshot.docs.map(_mapDocToPlace).toList();
      places.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return places;
    });
  }

  // ==================== REVIEWS ====================

  /// Stream of reviews for a place
  Stream<List<ReviewEntity>> watchReviewsByPlace(String placeId) {
    return _firestore
        .collection(FirestoreConstants.reviews)
        .where(FirestoreConstants.reviewPlaceId, isEqualTo: placeId)
        .orderBy(FirestoreConstants.reviewCreatedAt, descending: true)
        .limit(50)
        .snapshots()
        .asyncMap((snapshot) async {
      final reviews = <ReviewEntity>[];
      for (final doc in snapshot.docs) {
        reviews.add(await _mapDocToReviewWithUser(doc));
      }
      return reviews;
    });
  }

  /// Stream of reviews by user
  Stream<List<ReviewEntity>> watchReviewsByUser(String userId) {
    return _firestore
        .collection(FirestoreConstants.reviews)
        .where(FirestoreConstants.reviewUserId, isEqualTo: userId)
        .orderBy(FirestoreConstants.reviewCreatedAt, descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_mapDocToReview).toList());
  }

  // ==================== FAVORITES ====================

  /// Stream of favorite place IDs
  Stream<Set<String>> watchFavoriteIds(String userId) {
    return _firestore
        .collection(FirestoreConstants.favorites)
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return <String>{};
      final data = doc.data();
      final placeIds = List<String>.from(
        data?[FirestoreConstants.favoritePlaceIds] ?? [],
      );
      return placeIds.toSet();
    });
  }

  /// Stream of favorite places
  Stream<List<PlaceEntity>> watchFavorites(String userId) {
    return watchFavoriteIds(userId).asyncMap((placeIds) async {
      if (placeIds.isEmpty) return <PlaceEntity>[];

      final places = <PlaceEntity>[];
      for (final placeId in placeIds) {
        try {
          final doc = await _firestore
              .collection(FirestoreConstants.places)
              .doc(placeId)
              .get();
          if (doc.exists) {
            final place = _mapDocToPlace(doc);
            if (place.isApproved) {
              places.add(place);
            }
          }
        } catch (e) {
          debugPrint('Error loading favorite place $placeId: $e');
        }
      }
      return places;
    });
  }

  // ==================== ADMIN STATS ====================

  /// Stream of pending places count
  Stream<int> watchPendingPlacesCount() {
    return _firestore
        .collection(FirestoreConstants.places)
        .where(FirestoreConstants.placeIsApproved, isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Stream of total approved places count
  Stream<int> watchApprovedPlacesCount() {
    return _firestore
        .collection(FirestoreConstants.places)
        .where(FirestoreConstants.placeIsApproved, isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // ==================== MAPPERS ====================

  PlaceEntity _mapDocToPlace(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final location = data[FirestoreConstants.placeLocation] as GeoPoint?;

    // Parse openingHours safely
    Map<String, String>? openingHours;
    final rawOpeningHours = data[FirestoreConstants.placeOpeningHours];
    if (rawOpeningHours != null && rawOpeningHours is Map) {
      openingHours = Map<String, String>.from(
        rawOpeningHours.map((key, value) => MapEntry(key.toString(), value.toString())),
      );
    }

    return PlaceEntity(
      id: doc.id,
      name: data[FirestoreConstants.placeName] ?? '',
      address: data[FirestoreConstants.placeAddress] ?? '',
      latitude: location?.latitude ?? 0,
      longitude: location?.longitude ?? 0,
      images: List<String>.from(data[FirestoreConstants.placeImages] ?? []),
      ownerId: data[FirestoreConstants.placeOwnerId] ?? '',
      avgRating: (data[FirestoreConstants.placeAvgRating] ?? 0).toDouble(),
      reviewCount: data[FirestoreConstants.placeReviewCount] ?? 0,
      category: PlaceCategory.fromString(data[FirestoreConstants.placeCategory]),
      description: data[FirestoreConstants.placeDescription],
      phone: data[FirestoreConstants.placePhone],
      openingHours: openingHours,
      isApproved: data[FirestoreConstants.placeIsApproved] ?? false,
      createdAt: (data[FirestoreConstants.placeCreatedAt] as Timestamp?)
              ?.toDate() ??
          DateTime.now(),
    );
  }

  ReviewEntity _mapDocToReview(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ReviewEntity(
      id: doc.id,
      placeId: data[FirestoreConstants.reviewPlaceId] ?? '',
      userId: data[FirestoreConstants.reviewUserId] ?? '',
      rating: (data[FirestoreConstants.reviewRating] ?? 0).toDouble(),
      comment: data[FirestoreConstants.reviewComment] ?? '',
      images: List<String>.from(data[FirestoreConstants.reviewImages] ?? []),
      createdAt: (data[FirestoreConstants.reviewCreatedAt] as Timestamp?)
              ?.toDate() ??
          DateTime.now(),
      ownerReply: data[FirestoreConstants.reviewOwnerReply],
      ownerReplyAt: (data[FirestoreConstants.reviewOwnerReplyAt] as Timestamp?)
          ?.toDate(),
    );
  }

  Future<ReviewEntity> _mapDocToReviewWithUser(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final data = doc.data()!;
    final userId = data[FirestoreConstants.reviewUserId] as String?;

    String? userName;
    String? userAvatar;

    if (userId != null) {
      try {
        final userDoc = await _firestore
            .collection(FirestoreConstants.users)
            .doc(userId)
            .get();
        if (userDoc.exists) {
          userName = userDoc.data()?[FirestoreConstants.userName];
          userAvatar = userDoc.data()?[FirestoreConstants.userAvatar];
        }
      } catch (_) {}
    }

    return ReviewEntity(
      id: doc.id,
      placeId: data[FirestoreConstants.reviewPlaceId] ?? '',
      userId: userId ?? '',
      userName: userName,
      userAvatar: userAvatar,
      rating: (data[FirestoreConstants.reviewRating] ?? 0).toDouble(),
      comment: data[FirestoreConstants.reviewComment] ?? '',
      images: List<String>.from(data[FirestoreConstants.reviewImages] ?? []),
      createdAt: (data[FirestoreConstants.reviewCreatedAt] as Timestamp?)
              ?.toDate() ??
          DateTime.now(),
      ownerReply: data[FirestoreConstants.reviewOwnerReply],
      ownerReplyAt: (data[FirestoreConstants.reviewOwnerReplyAt] as Timestamp?)
          ?.toDate(),
    );
  }
}

/// Global realtime service instance
final realtimeService = RealtimeService();
