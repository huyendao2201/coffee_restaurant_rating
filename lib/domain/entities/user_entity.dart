import 'package:freezed_annotation/freezed_annotation.dart';
import '../../shared/enums/user_role.dart';

part 'user_entity.freezed.dart';
part 'user_entity.g.dart';

/// User entity
@freezed
class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String id,
    required String name,
    required String email,
    String? avatar,
    @Default(UserRole.user) UserRole role,
    required DateTime createdAt,
  }) = _UserEntity;

  factory UserEntity.fromJson(Map<String, dynamic> json) =>
      _$UserEntityFromJson(json);
}
