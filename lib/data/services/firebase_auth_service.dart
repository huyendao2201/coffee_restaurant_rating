import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../shared/constants/firestore_constants.dart';
import '../../shared/enums/user_role.dart';
import '../../shared/exceptions/app_exception.dart';

/// Firebase Authentication service
class FirebaseAuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  FirebaseAuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: _getAuthErrorMessage(e.code),
        code: e.code,
        originalError: e,
      );
    }
  }

  /// Sign up with email and password
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: _getAuthErrorMessage(e.code),
        code: e.code,
        originalError: e,
      );
    }
  }

  /// Create user document in Firestore
  Future<void> createUserDocument({
    required String uid,
    required String email,
    required String name,
    String? avatar,
    UserRole role = UserRole.user,
  }) async {
    try {
      await _firestore.collection(FirestoreConstants.users).doc(uid).set({
        FirestoreConstants.userName: name,
        FirestoreConstants.userEmail: email,
        FirestoreConstants.userAvatar: avatar,
        FirestoreConstants.userRole: role.name,
        FirestoreConstants.userCreatedAt: FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException(
        message: 'Không thể tạo tài khoản',
        code: e.code,
        originalError: e,
      );
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: 'Không thể đăng xuất',
        code: e.code,
        originalError: e,
      );
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: _getAuthErrorMessage(e.code),
        code: e.code,
        originalError: e,
      );
    }
  }

  /// Update display name
  Future<void> updateDisplayName(String name) async {
    try {
      await _auth.currentUser?.updateDisplayName(name);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: 'Không thể cập nhật tên',
        code: e.code,
        originalError: e,
      );
    }
  }

  /// Update photo URL
  Future<void> updatePhotoUrl(String url) async {
    try {
      await _auth.currentUser?.updatePhotoURL(url);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: 'Không thể cập nhật ảnh đại diện',
        code: e.code,
        originalError: e,
      );
    }
  }

  /// Get auth error message in Vietnamese
  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Không tìm thấy tài khoản với email này';
      case 'wrong-password':
        return 'Mật khẩu không đúng';
      case 'email-already-in-use':
        return 'Email đã được sử dụng';
      case 'invalid-email':
        return 'Email không hợp lệ';
      case 'weak-password':
        return 'Mật khẩu quá yếu';
      case 'user-disabled':
        return 'Tài khoản đã bị vô hiệu hóa';
      case 'too-many-requests':
        return 'Quá nhiều yêu cầu. Vui lòng thử lại sau';
      case 'operation-not-allowed':
        return 'Phương thức đăng nhập không được phép';
      case 'invalid-credential':
        return 'Thông tin đăng nhập không hợp lệ';
      default:
        return 'Đã xảy ra lỗi. Vui lòng thử lại';
    }
  }
}
