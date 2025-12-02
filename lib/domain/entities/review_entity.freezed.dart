// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ReviewEntity _$ReviewEntityFromJson(Map<String, dynamic> json) {
  return _ReviewEntity.fromJson(json);
}

/// @nodoc
mixin _$ReviewEntity {
  String get id => throw _privateConstructorUsedError;
  String get placeId => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  double get rating => throw _privateConstructorUsedError;
  String get comment => throw _privateConstructorUsedError;
  List<String> get images => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  String? get ownerReply => throw _privateConstructorUsedError;
  DateTime? get ownerReplyAt =>
      throw _privateConstructorUsedError; // Populated fields
  String? get userName => throw _privateConstructorUsedError;
  String? get userAvatar => throw _privateConstructorUsedError;

  /// Serializes this ReviewEntity to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ReviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReviewEntityCopyWith<ReviewEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReviewEntityCopyWith<$Res> {
  factory $ReviewEntityCopyWith(
          ReviewEntity value, $Res Function(ReviewEntity) then) =
      _$ReviewEntityCopyWithImpl<$Res, ReviewEntity>;
  @useResult
  $Res call(
      {String id,
      String placeId,
      String userId,
      double rating,
      String comment,
      List<String> images,
      DateTime createdAt,
      String? ownerReply,
      DateTime? ownerReplyAt,
      String? userName,
      String? userAvatar});
}

/// @nodoc
class _$ReviewEntityCopyWithImpl<$Res, $Val extends ReviewEntity>
    implements $ReviewEntityCopyWith<$Res> {
  _$ReviewEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? placeId = null,
    Object? userId = null,
    Object? rating = null,
    Object? comment = null,
    Object? images = null,
    Object? createdAt = null,
    Object? ownerReply = freezed,
    Object? ownerReplyAt = freezed,
    Object? userName = freezed,
    Object? userAvatar = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      placeId: null == placeId
          ? _value.placeId
          : placeId // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      rating: null == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      comment: null == comment
          ? _value.comment
          : comment // ignore: cast_nullable_to_non_nullable
              as String,
      images: null == images
          ? _value.images
          : images // ignore: cast_nullable_to_non_nullable
              as List<String>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      ownerReply: freezed == ownerReply
          ? _value.ownerReply
          : ownerReply // ignore: cast_nullable_to_non_nullable
              as String?,
      ownerReplyAt: freezed == ownerReplyAt
          ? _value.ownerReplyAt
          : ownerReplyAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      userName: freezed == userName
          ? _value.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String?,
      userAvatar: freezed == userAvatar
          ? _value.userAvatar
          : userAvatar // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReviewEntityImplCopyWith<$Res>
    implements $ReviewEntityCopyWith<$Res> {
  factory _$$ReviewEntityImplCopyWith(
          _$ReviewEntityImpl value, $Res Function(_$ReviewEntityImpl) then) =
      __$$ReviewEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String placeId,
      String userId,
      double rating,
      String comment,
      List<String> images,
      DateTime createdAt,
      String? ownerReply,
      DateTime? ownerReplyAt,
      String? userName,
      String? userAvatar});
}

/// @nodoc
class __$$ReviewEntityImplCopyWithImpl<$Res>
    extends _$ReviewEntityCopyWithImpl<$Res, _$ReviewEntityImpl>
    implements _$$ReviewEntityImplCopyWith<$Res> {
  __$$ReviewEntityImplCopyWithImpl(
      _$ReviewEntityImpl _value, $Res Function(_$ReviewEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? placeId = null,
    Object? userId = null,
    Object? rating = null,
    Object? comment = null,
    Object? images = null,
    Object? createdAt = null,
    Object? ownerReply = freezed,
    Object? ownerReplyAt = freezed,
    Object? userName = freezed,
    Object? userAvatar = freezed,
  }) {
    return _then(_$ReviewEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      placeId: null == placeId
          ? _value.placeId
          : placeId // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      rating: null == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      comment: null == comment
          ? _value.comment
          : comment // ignore: cast_nullable_to_non_nullable
              as String,
      images: null == images
          ? _value._images
          : images // ignore: cast_nullable_to_non_nullable
              as List<String>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      ownerReply: freezed == ownerReply
          ? _value.ownerReply
          : ownerReply // ignore: cast_nullable_to_non_nullable
              as String?,
      ownerReplyAt: freezed == ownerReplyAt
          ? _value.ownerReplyAt
          : ownerReplyAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      userName: freezed == userName
          ? _value.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String?,
      userAvatar: freezed == userAvatar
          ? _value.userAvatar
          : userAvatar // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ReviewEntityImpl implements _ReviewEntity {
  const _$ReviewEntityImpl(
      {required this.id,
      required this.placeId,
      required this.userId,
      required this.rating,
      required this.comment,
      final List<String> images = const [],
      required this.createdAt,
      this.ownerReply,
      this.ownerReplyAt,
      this.userName,
      this.userAvatar})
      : _images = images;

  factory _$ReviewEntityImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReviewEntityImplFromJson(json);

  @override
  final String id;
  @override
  final String placeId;
  @override
  final String userId;
  @override
  final double rating;
  @override
  final String comment;
  final List<String> _images;
  @override
  @JsonKey()
  List<String> get images {
    if (_images is EqualUnmodifiableListView) return _images;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_images);
  }

  @override
  final DateTime createdAt;
  @override
  final String? ownerReply;
  @override
  final DateTime? ownerReplyAt;
// Populated fields
  @override
  final String? userName;
  @override
  final String? userAvatar;

  @override
  String toString() {
    return 'ReviewEntity(id: $id, placeId: $placeId, userId: $userId, rating: $rating, comment: $comment, images: $images, createdAt: $createdAt, ownerReply: $ownerReply, ownerReplyAt: $ownerReplyAt, userName: $userName, userAvatar: $userAvatar)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReviewEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.placeId, placeId) || other.placeId == placeId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.comment, comment) || other.comment == comment) &&
            const DeepCollectionEquality().equals(other._images, _images) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.ownerReply, ownerReply) ||
                other.ownerReply == ownerReply) &&
            (identical(other.ownerReplyAt, ownerReplyAt) ||
                other.ownerReplyAt == ownerReplyAt) &&
            (identical(other.userName, userName) ||
                other.userName == userName) &&
            (identical(other.userAvatar, userAvatar) ||
                other.userAvatar == userAvatar));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      placeId,
      userId,
      rating,
      comment,
      const DeepCollectionEquality().hash(_images),
      createdAt,
      ownerReply,
      ownerReplyAt,
      userName,
      userAvatar);

  /// Create a copy of ReviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReviewEntityImplCopyWith<_$ReviewEntityImpl> get copyWith =>
      __$$ReviewEntityImplCopyWithImpl<_$ReviewEntityImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReviewEntityImplToJson(
      this,
    );
  }
}

abstract class _ReviewEntity implements ReviewEntity {
  const factory _ReviewEntity(
      {required final String id,
      required final String placeId,
      required final String userId,
      required final double rating,
      required final String comment,
      final List<String> images,
      required final DateTime createdAt,
      final String? ownerReply,
      final DateTime? ownerReplyAt,
      final String? userName,
      final String? userAvatar}) = _$ReviewEntityImpl;

  factory _ReviewEntity.fromJson(Map<String, dynamic> json) =
      _$ReviewEntityImpl.fromJson;

  @override
  String get id;
  @override
  String get placeId;
  @override
  String get userId;
  @override
  double get rating;
  @override
  String get comment;
  @override
  List<String> get images;
  @override
  DateTime get createdAt;
  @override
  String? get ownerReply;
  @override
  DateTime? get ownerReplyAt; // Populated fields
  @override
  String? get userName;
  @override
  String? get userAvatar;

  /// Create a copy of ReviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReviewEntityImplCopyWith<_$ReviewEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
