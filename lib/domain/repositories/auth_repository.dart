import 'package:dartz/dartz.dart';
import '../../shared/exceptions/app_exception.dart';
import '../entities/user_entity.dart';

/// Abstract auth repository
abstract class AuthRepository {
  /// Get current user
  Future<UserEntity?> getCurrentUser();

  /// Sign in with email and password
  Future<Either<AppException, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Sign up with email and password
  Future<Either<AppException, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  });

  /// Sign in with Google
  Future<Either<AppException, UserEntity>> signInWithGoogle();

  /// Sign out
  Future<Either<AppException, void>> signOut();

  /// Reset password
  Future<Either<AppException, void>> resetPassword(String email);

  /// Update user profile
  Future<Either<AppException, UserEntity>> updateProfile({
    String? name,
    String? avatar,
  });

  /// Stream of auth state changes
  Stream<UserEntity?> get authStateChanges;
}
