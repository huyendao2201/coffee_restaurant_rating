import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../domain/entities/place_entity.dart';
import '../../domain/repositories/place_repository.dart';
import '../../shared/constants/firestore_constants.dart';
import '../../shared/enums/place_category.dart';
import '../../shared/exceptions/app_exception.dart';
import '../services/firestore_service.dart';

/// Place repository implementation
class PlaceRepositoryImpl implements PlaceRepository {
  final FirestoreService _firestoreService;

  PlaceRepositoryImpl({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  @override
  Future<Either<AppException, List<PlaceEntity>>> getPlaces({
    int limit = 20,
    String? lastDocId,
    PlaceCategory? category,
    bool? isApproved,
  }) async {
    try {
      print('🔍 Loading places: category=$category, isApproved=$isApproved');
      
      // Query đơn giản hơn để tránh cần composite index
      Query<Map<String, dynamic>> query = _firestoreService.collection(FirestoreConstants.places);
      
      // Chỉ filter theo isApproved nếu cần
      if (isApproved != null) {
        query = query.where(FirestoreConstants.placeIsApproved, isEqualTo: isApproved);
      }
      
      // Filter theo category nếu có
      if (category != null) {
        query = query.where(FirestoreConstants.placeCategory, isEqualTo: category.name);
      }
      
      // Limit
      query = query.limit(limit);
      
      final snapshot = await query.get();
      print('📦 Found ${snapshot.docs.length} places');
      
      final places = snapshot.docs.map(_mapDocToPlace).toList();
      
      // Sort locally by createdAt
      places.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return Right(places);
    } on AppException catch (e) {
      print('❌ AppException: ${e.message}');
      return Left(e);
    } catch (e) {
      print('❌ Error loading places: $e');
      return Left(FirestoreException(
        message: 'Không thể tải danh sách quán: $e',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, PlaceEntity>> getPlaceById(String id) async {
    try {
      final doc = await _firestoreService.getDocument(
        FirestoreConstants.places,
        id,
      );

      if (!doc.exists) {
        return Left(const FirestoreException(
          message: 'Không tìm thấy quán',
        ));
      }

      return Right(_mapDocToPlace(doc));
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể tải thông tin quán',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, List<PlaceEntity>>> getPlacesByOwner(
    String ownerId,
  ) async {
    try {
      final snapshot = await _firestoreService.getDocuments(
        FirestoreConstants.places,
        filters: [
          QueryFilter(
            field: FirestoreConstants.placeOwnerId,
            operator: FilterOperator.isEqualTo,
            value: ownerId,
          ),
        ],
        orderBy: FirestoreConstants.placeCreatedAt,
        descending: true,
      );

      final places = snapshot.docs.map(_mapDocToPlace).toList();
      return Right(places);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể tải danh sách quán',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, List<PlaceEntity>>> searchPlaces(
    String query, {
    PlaceCategory? category,
    int limit = 20,
  }) async {
    try {
      final queryLower = query.trim().toLowerCase();
      
      // Build base query - only approved places
      Query<Map<String, dynamic>> firestoreQuery = _firestoreService
          .collection(FirestoreConstants.places)
          .where(FirestoreConstants.placeIsApproved, isEqualTo: true);
      
      // Add category filter if specified
      if (category != null) {
        firestoreQuery = firestoreQuery.where(
          FirestoreConstants.placeCategory,
          isEqualTo: category.name,
        );
      }
      
      // Get all matching places
      final snapshot = await firestoreQuery.limit(100).get();
      
      // Filter by name locally (case-insensitive search)
      var places = snapshot.docs.map(_mapDocToPlace).toList();
      
      if (queryLower.isNotEmpty) {
        places = places.where((place) {
          final nameLower = place.name.toLowerCase();
          final addressLower = place.address.toLowerCase();
          return nameLower.contains(queryLower) || 
                 addressLower.contains(queryLower);
        }).toList();
      }
      
      // Sort by relevance (exact match first, then by rating)
      places.sort((a, b) {
        final aNameLower = a.name.toLowerCase();
        final bNameLower = b.name.toLowerCase();
        
        // Exact match first
        if (aNameLower.startsWith(queryLower) && !bNameLower.startsWith(queryLower)) {
          return -1;
        }
        if (!aNameLower.startsWith(queryLower) && bNameLower.startsWith(queryLower)) {
          return 1;
        }
        
        // Then by rating
        return b.avgRating.compareTo(a.avgRating);
      });
      
      return Right(places.take(limit).toList());
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể tìm kiếm quán',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, List<PlaceEntity>>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    double radiusInKm = 5,
  }) async {
    try {
      // Get all approved places and filter by distance
      // For production, consider using GeoFirestore or similar
      final snapshot = await _firestoreService.getDocuments(
        FirestoreConstants.places,
        filters: [
          QueryFilter(
            field: FirestoreConstants.placeIsApproved,
            operator: FilterOperator.isEqualTo,
            value: true,
          ),
        ],
      );

      final places = snapshot.docs
          .map(_mapDocToPlace)
          .where((place) {
            final distance = _calculateDistance(
              latitude,
              longitude,
              place.latitude,
              place.longitude,
            );
            return distance <= radiusInKm;
          })
          .toList();

      // Sort by distance
      places.sort((a, b) {
        final distA = _calculateDistance(latitude, longitude, a.latitude, a.longitude);
        final distB = _calculateDistance(latitude, longitude, b.latitude, b.longitude);
        return distA.compareTo(distB);
      });

      return Right(places);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể tải quán gần đây',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, PlaceEntity>> createPlace(
    PlaceEntity place,
  ) async {
    try {
      final data = _placeToMap(place);
      data[FirestoreConstants.placeCreatedAt] = FieldValue.serverTimestamp();

      final docRef = await _firestoreService.createDocument(
        FirestoreConstants.places,
        data,
      );

      final doc = await docRef.get();
      return Right(_mapDocToPlace(doc));
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể tạo quán mới',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, PlaceEntity>> updatePlace(
    PlaceEntity place,
  ) async {
    try {
      final data = _placeToMap(place);
      data.remove(FirestoreConstants.placeCreatedAt);

      await _firestoreService.updateDocument(
        FirestoreConstants.places,
        place.id,
        data,
      );

      final doc = await _firestoreService.getDocument(
        FirestoreConstants.places,
        place.id,
      );

      return Right(_mapDocToPlace(doc));
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể cập nhật quán',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> deletePlace(String id) async {
    try {
      await _firestoreService.deleteDocument(FirestoreConstants.places, id);
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể xóa quán',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> approvePlace(String id) async {
    try {
      await _firestoreService.updateDocument(
        FirestoreConstants.places,
        id,
        {FirestoreConstants.placeIsApproved: true},
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể phê duyệt quán',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> unapprovePlace(String id) async {
    try {
      await _firestoreService.updateDocument(
        FirestoreConstants.places,
        id,
        {FirestoreConstants.placeIsApproved: false},
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể hủy duyệt quán',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> updatePlaceRating(
    String placeId,
    double newAvgRating,
    int newReviewCount,
  ) async {
    try {
      await _firestoreService.updateDocument(
        FirestoreConstants.places,
        placeId,
        {
          FirestoreConstants.placeAvgRating: newAvgRating,
          FirestoreConstants.placeReviewCount: newReviewCount,
        },
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể cập nhật đánh giá',
        originalError: e,
      ));
    }
  }

  PlaceEntity _mapDocToPlace(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final location = data[FirestoreConstants.placeLocation] as GeoPoint?;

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
      openingHours: _parseOpeningHours(data[FirestoreConstants.placeOpeningHours]),
      isApproved: data[FirestoreConstants.placeIsApproved] ?? false,
      createdAt: (data[FirestoreConstants.placeCreatedAt] as Timestamp?)
              ?.toDate() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> _placeToMap(PlaceEntity place) {
    return {
      FirestoreConstants.placeName: place.name,
      FirestoreConstants.placeAddress: place.address,
      FirestoreConstants.placeLocation: GeoPoint(place.latitude, place.longitude),
      FirestoreConstants.placeImages: place.images,
      FirestoreConstants.placeOwnerId: place.ownerId,
      FirestoreConstants.placeAvgRating: place.avgRating,
      FirestoreConstants.placeReviewCount: place.reviewCount,
      FirestoreConstants.placeCategory: place.category.name,
      FirestoreConstants.placeDescription: place.description,
      FirestoreConstants.placePhone: place.phone,
      FirestoreConstants.placeOpeningHours: place.openingHours,
      FirestoreConstants.placeIsApproved: place.isApproved,
    };
  }

  /// Parse openingHours - có thể là String hoặc Map
  Map<String, String>? _parseOpeningHours(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      // Nếu là String, tạo map với key 'default'
      return {'default': value};
    }
    if (value is Map) {
      // Convert all keys and values to String safely
      return Map<String, String>.from(
        value.map((key, val) => MapEntry(key.toString(), val.toString())),
      );
    }
    return null;
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    // Haversine formula
    const p = 0.017453292519943295;
    final a = 0.5 -
        _cos((lat2 - lat1) * p) / 2 +
        _cos(lat1 * p) * _cos(lat2 * p) * (1 - _cos((lon2 - lon1) * p)) / 2;
    return 12742 * _asin(_sqrt(a));
  }

  double _cos(double x) => _cosTable(x);
  double _asin(double x) => _asinTable(x);
  double _sqrt(double x) => x >= 0 ? _sqrtNewton(x) : 0;

  double _cosTable(double x) {
    // Simple cos approximation
    x = x % (2 * 3.141592653589793);
    double result = 1.0;
    double term = 1.0;
    for (int i = 1; i <= 10; i++) {
      term *= -x * x / ((2 * i - 1) * (2 * i));
      result += term;
    }
    return result;
  }

  double _asinTable(double x) {
    // Simple asin approximation
    if (x < -1) x = -1;
    if (x > 1) x = 1;
    double result = x;
    double term = x;
    for (int i = 1; i <= 10; i++) {
      term *= x * x * (2 * i - 1) * (2 * i - 1) / ((2 * i) * (2 * i + 1));
      result += term;
    }
    return result;
  }

  double _sqrtNewton(double x) {
    if (x == 0) return 0;
    double guess = x / 2;
    for (int i = 0; i < 10; i++) {
      guess = (guess + x / guess) / 2;
    }
    return guess;
  }
}
