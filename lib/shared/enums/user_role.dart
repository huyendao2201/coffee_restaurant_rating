/// User roles in the system
enum UserRole {
  user,
  owner,
  admin;

  /// Get display name in Vietnamese
  String get displayName {
    switch (this) {
      case UserRole.user:
        return 'Người dùng';
      case UserRole.owner:
        return 'Chủ quán';
      case UserRole.admin:
        return 'Quản trị viên';
    }
  }

  /// Parse from string
  static UserRole fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'owner':
        return UserRole.owner;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.user;
    }
  }

  /// Check if user can manage places
  bool get canManagePlaces => this == UserRole.owner || this == UserRole.admin;

  /// Check if user has admin privileges
  bool get isAdmin => this == UserRole.admin;
}

/// Extension for UserRole
extension UserRoleExtension on UserRole {
  static UserRole fromString(String? value) => UserRole.fromString(value);
}
