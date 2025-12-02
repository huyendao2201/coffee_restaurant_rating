import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../shared/constants/firestore_constants.dart';
import '../../shared/enums/user_role.dart';
import '../../shared/exceptions/app_exception.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

/// Auth repository implementation
class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthService _authService;
  final FirestoreService _firestoreService;

  AuthRepositoryImpl({
    required FirebaseAuthService authService,
    required FirestoreService firestoreService,
  })  : _authService = authService,
        _firestoreService = firestoreService;

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _authService.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestoreService.getDocument(
        FirestoreConstants.users,
        user.uid,
      );

      if (!doc.exists) return null;

      return _mapDocToUser(doc);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Either<AppException, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      final doc = await _firestoreService.getDocument(
        FirestoreConstants.users,
        credential.user!.uid,
      );

      if (!doc.exists) {
        return Left(const AuthException(
          message: 'Không tìm thấy thông tin người dùng',
        ));
      }

      return Right(_mapDocToUser(doc));
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(AuthException(
        message: 'Đăng nhập thất bại',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final credential = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );

      await _authService.createUserDocument(
        uid: credential.user!.uid,
        email: email,
        name: name,
      );

      await _authService.updateDisplayName(name);

      final user = UserEntity(
        id: credential.user!.uid,
        name: name,
        email: email,
        role: UserRole.user,
        createdAt: DateTime.now(),
      );

      return Right(user);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(AuthException(
        message: 'Đăng ký thất bại',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, UserEntity>> signInWithGoogle() async {
    // TODO: Implement Google Sign In
    return Left(const AuthException(
      message: 'Chức năng đang được phát triển',
    ));
  }

  @override
  Future<Either<AppException, void>> signOut() async {
    try {
      await _authService.signOut();
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(AuthException(
        message: 'Đăng xuất thất bại',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, void>> resetPassword(String email) async {
    try {
      await _authService.resetPassword(email);
      return const Right(null);
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(AuthException(
        message: 'Gửi email đặt lại mật khẩu thất bại',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<AppException, UserEntity>> updateProfile({
    String? name,
    String? avatar,
  }) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return Left(const AuthException(
          message: 'Chưa đăng nhập',
        ));
      }

      final updates = <String, dynamic>{};
      if (name != null) {
        updates[FirestoreConstants.userName] = name;
        await _authService.updateDisplayName(name);
      }
      if (avatar != null) {
        updates[FirestoreConstants.userAvatar] = avatar;
        await _authService.updatePhotoUrl(avatar);
      }

      if (updates.isNotEmpty) {
        await _firestoreService.updateDocument(
          FirestoreConstants.users,
          user.uid,
          updates,
        );
      }

      final doc = await _firestoreService.getDocument(
        FirestoreConstants.users,
        user.uid,
      );

      return Right(_mapDocToUser(doc));
    } on AppException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(AuthException(
        message: 'Cập nhật thông tin thất bại',
        originalError: e,
      ));
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges {
    return _authService.authStateChanges.asyncMap((user) async {
      if (user == null) return null;

      try {
        final doc = await _firestoreService.getDocument(
          FirestoreConstants.users,
          user.uid,
        );

        if (!doc.exists) return null;
        return _mapDocToUser(doc);
      } catch (e) {
        return null;
      }
    });
  }

  UserEntity _mapDocToUser(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return UserEntity(
      id: doc.id,
      name: data[FirestoreConstants.userName] ?? '',
      email: data[FirestoreConstants.userEmail] ?? '',
      avatar: data[FirestoreConstants.userAvatar],
      role: UserRole.fromString(data[FirestoreConstants.userRole]),
      createdAt: (data[FirestoreConstants.userCreatedAt] as Timestamp?)
              ?.toDate() ??
          DateTime.now(),
    );
  }
}
