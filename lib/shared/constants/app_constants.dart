/// App constants
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'Coffee & Restaurant';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;

  // Image
  static const int maxImageSize = 1024 * 1024 * 5; // 5MB
  static const int imageQuality = 80;
  static const int thumbnailSize = 200;

  // Map
  static const double defaultLatitude = 10.8231; // Ho Chi Minh City
  static const double defaultLongitude = 106.6297;
  static const double defaultZoom = 14.0;
  static const double searchRadius = 5000; // meters

  // Cache
  static const Duration cacheExpiration = Duration(hours: 1);

  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 100;
  static const int maxCommentLength = 1000;
  static const int maxAddressLength = 200;

  // Rating
  static const int minRating = 1;
  static const int maxRating = 5;

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 15);
}
