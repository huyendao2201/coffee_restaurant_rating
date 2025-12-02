import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../domain/entities/place_entity.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../../shared/constants/firestore_constants.dart';
import '../../shared/enums/place_category.dart';
import '../../shared/exceptions/app_exception.dart';
import '../services/firestore_service.dart';

/// Favorite repository implementation
class FavoriteRepositoryImpl implements FavoriteRepository {
  final FirestoreService _firestoreService;

  FavoriteRepositoryImpl({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  @override
  Future<Either<AppException, List<PlaceEntity>>> getFavorites(
    String userId,
  ) async {
    try {
      print('🔍 Loading favorites for user: $userId');
      
      final doc = await _firestoreService.getDocument(
        FirestoreConstants.favorites,
        userId,
      );

      if (!doc.exists) {
        print('📭 No favorites document found');
        return const Right([]);
      }

      final data = doc.data();
      print('📦 Favorites data: $data');
      
      final placeIds = List<String>.from(
        data?[FirestoreConstants.favoritePlaceIds] ?? [],
      );
      
      print('📋 Place IDs: $placeIds');

      if (placeIds.isEmpty) {
        print('📭 No favorite places');
        return const Right([]);
      }

      // Get places by IDs - chỉ lấy quán đã được duyệt
      final places = <PlaceEntity>[];
      for (final placeId in placeIds) {
        try {
          final placeDoc = await _firestoreService.getDocument(
            FirestoreConstants.places,
            placeId,
          );
          if (placeDoc.exists) {
            final place = _mapDocToPlace(placeDoc);
            // Chỉ thêm quán đã được duyệt
            if (place.isApproved) {
              places.add(place);
            }
          }
        } catch (e) {
          print('⚠️ Error loading place $placeId: $e');
        }
      }

      print('✅ Loaded ${places.length} favorite places');
      return Right(places);
    } on AppException catch (e) {
      print('❌ AppException: ${e.message}');
      return Left(e);
    } catch (e) {
      print('❌ Error loading favorites: $e');
      return Left(FirestoreException(
        message: 'Không thể tải danh sách yêu thích',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, bool>> isFavorite(
    String userId,
    String placeId,
  ) async {
    try {
      final doc = await _firestoreService.getDocument(
        FirestoreConstants.favorites,
        userId,
      );

      if (!doc.exists) {
        return const Right(false);
      }

      final placeIds = List<String>.from(
        doc.data()?[FirestoreConstants.favoritePlaceIds] ?? [],
      );

      return Right(placeIds.contains(placeId));
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể kiểm tra yêu thích',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> addFavorite(
    String userId,
    String placeId,
  ) async {
    try {
      await _firestoreService.setDocument(
        FirestoreConstants.favorites,
        userId,
        {
          FirestoreConstants.favoritePlaceIds: FieldValue.arrayUnion([placeId]),
        },
        merge: true,
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể thêm vào yêu thích',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> removeFavorite(
    String userId,
    String placeId,
  ) async {
    try {
      await _firestoreService.setDocument(
        FirestoreConstants.favorites,
        userId,
        {
          FirestoreConstants.favoritePlaceIds:
              FieldValue.arrayRemove([placeId]),
        },
        merge: true,
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(FirestoreException(
        message: 'Không thể xóa khỏi yêu thích',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, bool>> toggleFavorite(
    String userId,
    String placeId,
  ) async {
    final isFavResult = await isFavorite(userId, placeId);

    return isFavResult.fold(
      (failure) => Left(failure),
      (isFav) async {
        if (isFav) {
          final result = await removeFavorite(userId, placeId);
          return result.fold(
            (failure) => Left(failure),
            (_) => const Right(false),
          );
        } else {
          final result = await addFavorite(userId, placeId);
          return result.fold(
            (failure) => Left(failure),
            (_) => const Right(true),
          );
        }
      },
    );
  }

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
}
