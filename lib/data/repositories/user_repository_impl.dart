import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../../shared/enums/user_role.dart';
import '../../shared/exceptions/app_exception.dart';
import '../services/firestore_service.dart';

/// User repository implementation
class UserRepositoryImpl implements UserRepository {
  final FirestoreService _firestoreService;
  static const String _collection = 'users';

  UserRepositoryImpl({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  @override
  Future<Either<AppException, UserEntity>> getUserById(String id) async {
    try {
      final doc = await _firestoreService.getDocument(_collection, id);

      if (!doc.exists || doc.data() == null) {
        return const Left(FirestoreException(
          message: 'Không tìm thấy người dùng',
          code: 'user_not_found',
        ));
      }

      final user = _mapDocToUser(doc);
      return Right(user);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error getting user by id: $e');
      return Left(FirestoreException(
        message: 'Không thể tải thông tin người dùng',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, List<UserEntity>>> getUsers({
    int limit = 20,
    String? lastDocId,
    UserRole? role,
  }) async {
    try {
      // Build filters
      final filters = <QueryFilter>[];
      if (role != null) {
        filters.add(QueryFilter(
          field: 'role',
          operator: FilterOperator.isEqualTo,
          value: role.name,
        ));
      }

      // Get last document for pagination
      DocumentSnapshot? startAfter;
      if (lastDocId != null) {
        final lastDoc = await _firestoreService.getDocument(_collection, lastDocId);
        if (lastDoc.exists) {
          startAfter = lastDoc;
        }
      }

      final snapshot = await _firestoreService.getDocuments(
        _collection,
        filters: filters.isNotEmpty ? filters : null,
        orderBy: 'createdAt',
        descending: true,
        limit: limit,
        startAfter: startAfter,
      );

      final users = snapshot.docs.map(_mapDocToUser).toList();
      return Right(users);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error getting users: $e');
      return Left(FirestoreException(
        message: 'Không thể tải danh sách người dùng',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> updateUserRole(
    String userId,
    UserRole role,
  ) async {
    try {
      await _firestoreService.updateDocument(
        _collection,
        userId,
        {'role': role.name},
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error updating user role: $e');
      return Left(FirestoreException(
        message: 'Không thể cập nhật vai trò người dùng',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> banUser(String userId) async {
    try {
      await _firestoreService.updateDocument(
        _collection,
        userId,
        {
          'isBanned': true,
          'bannedAt': FieldValue.serverTimestamp(),
        },
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error banning user: $e');
      return Left(FirestoreException(
        message: 'Không thể khóa người dùng',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> unbanUser(String userId) async {
    try {
      await _firestoreService.updateDocument(
        _collection,
        userId,
        {
          'isBanned': false,
          'bannedAt': null,
        },
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error unbanning user: $e');
      return Left(FirestoreException(
        message: 'Không thể mở khóa người dùng',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, List<UserEntity>>> searchUsers(
    String query,
  ) async {
    try {
      final queryLower = query.toLowerCase().trim();
      if (queryLower.isEmpty) {
        return const Right([]);
      }

      // Search by name (prefix search)
      final snapshot = await _firestoreService.firestore
          .collection(_collection)
          .where('nameLower', isGreaterThanOrEqualTo: queryLower)
          .where('nameLower', isLessThanOrEqualTo: '$queryLower\uf8ff')
          .limit(20)
          .get();

      // Also search by email
      final emailSnapshot = await _firestoreService.firestore
          .collection(_collection)
          .where('email', isGreaterThanOrEqualTo: queryLower)
          .where('email', isLessThanOrEqualTo: '$queryLower\uf8ff')
          .limit(20)
          .get();

      // Combine results and remove duplicates
      final allDocs = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final doc in snapshot.docs) {
        allDocs[doc.id] = doc;
      }
      for (final doc in emailSnapshot.docs) {
        allDocs[doc.id] = doc;
      }

      final users = allDocs.values.map(_mapDocToUser).toList();
      return Right(users);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Error searching users: $e');
      return Left(FirestoreException(
        message: 'Không thể tìm kiếm người dùng',
        originalError: e,
      ));
    }
  }

  /// Map Firestore document to UserEntity
  UserEntity _mapDocToUser(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return UserEntity(
      id: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      avatar: data['avatar'] as String?,
      role: UserRole.fromString(data['role'] as String?),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
