import '../constants/app_constants.dart';

/// Input validators
class Validators {
  Validators._();

  /// Validate email format
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email không được để trống';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Email không hợp lệ';
    }
    return null;
  }

  /// Validate password
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mật khẩu không được để trống';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'Mật khẩu phải có ít nhất ${AppConstants.minPasswordLength} ký tự';
    }
    return null;
  }

  /// Validate confirm password
  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Xác nhận mật khẩu không được để trống';
    }
    if (value != password) {
      return 'Mật khẩu không khớp';
    }
    return null;
  }

  /// Validate name
  static String? name(String? value) {
    if (value == null || value.isEmpty) {
      return 'Tên không được để trống';
    }
    if (value.length > AppConstants.maxNameLength) {
      return 'Tên không được quá ${AppConstants.maxNameLength} ký tự';
    }
    return null;
  }

  /// Validate place name
  static String? placeName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Tên quán không được để trống';
    }
    if (value.length > AppConstants.maxNameLength) {
      return 'Tên quán không được quá ${AppConstants.maxNameLength} ký tự';
    }
    return null;
  }

  /// Validate address
  static String? address(String? value) {
    if (value == null || value.isEmpty) {
      return 'Địa chỉ không được để trống';
    }
    if (value.length > AppConstants.maxAddressLength) {
      return 'Địa chỉ không được quá ${AppConstants.maxAddressLength} ký tự';
    }
    return null;
  }

  /// Validate phone number
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Phone is optional
    }
    final phoneRegex = RegExp(r'^[0-9]{10,11}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Số điện thoại không hợp lệ';
    }
    return null;
  }

  /// Validate comment/review
  static String? comment(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nội dung không được để trống';
    }
    if (value.length > AppConstants.maxCommentLength) {
      return 'Nội dung không được quá ${AppConstants.maxCommentLength} ký tự';
    }
    return null;
  }

  /// Validate rating
  static String? rating(int? value) {
    if (value == null) {
      return 'Vui lòng chọn đánh giá';
    }
    if (value < AppConstants.minRating || value > AppConstants.maxRating) {
      return 'Đánh giá phải từ ${AppConstants.minRating} đến ${AppConstants.maxRating} sao';
    }
    return null;
  }

  /// Validate required field
  static String? required(String? value, [String fieldName = 'Trường này']) {
    if (value == null || value.isEmpty) {
      return '$fieldName không được để trống';
    }
    return null;
  }
}
