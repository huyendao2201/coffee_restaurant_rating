import 'package:dartz/dartz.dart';
import '../../shared/exceptions/app_exception.dart';
import '../../shared/enums/user_role.dart';
import '../entities/user_entity.dart';

/// Abstract user repository
abstract class UserRepository {
  /// Get user by ID
  Future<Either<AppException, UserEntity>> getUserById(String id);

  /// Get all users (admin only)
  Future<Either<AppException, List<UserEntity>>> getUsers({
    int limit = 20,
    String? lastDocId,
    UserRole? role,
  });

  /// Update user role (admin only)
  Future<Either<AppException, void>> updateUserRole(String userId, UserRole role);

  /// Ban user (admin only)
  Future<Either<AppException, void>> banUser(String userId);

  /// Unban user (admin only)
  Future<Either<AppException, void>> unbanUser(String userId);

  /// Search users by name or email
  Future<Either<AppException, List<UserEntity>>> searchUsers(String query);
}
