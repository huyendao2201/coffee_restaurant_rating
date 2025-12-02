/// Firestore collection and field constants
class FirestoreConstants {
  FirestoreConstants._();

  // Collections
  static const String users = 'users';
  static const String places = 'places';
  static const String reviews = 'reviews';
  static const String favorites = 'favorites';
  static const String reports = 'reports';

  // User fields
  static const String userName = 'name';
  static const String userEmail = 'email';
  static const String userAvatar = 'avatar';
  static const String userRole = 'role';
  static const String userCreatedAt = 'createdAt';

  // Place fields
  static const String placeName = 'name';
  static const String placeAddress = 'address';
  static const String placeLocation = 'location';
  static const String placeImages = 'images';
  static const String placeOwnerId = 'ownerId';
  static const String placeAvgRating = 'avgRating';
  static const String placeReviewCount = 'reviewCount';
  static const String placeCreatedAt = 'createdAt';
  static const String placeCategory = 'category';
  static const String placeDescription = 'description';
  static const String placePhone = 'phone';
  static const String placeOpeningHours = 'openingHours';
  static const String placeIsApproved = 'isApproved';

  // Review fields
  static const String reviewPlaceId = 'placeId';
  static const String reviewUserId = 'userId';
  static const String reviewRating = 'rating';
  static const String reviewComment = 'comment';
  static const String reviewImages = 'images';
  static const String reviewCreatedAt = 'createdAt';
  static const String reviewOwnerReply = 'ownerReply';
  static const String reviewOwnerReplyAt = 'ownerReplyAt';

  // Favorite fields
  static const String favoritePlaceIds = 'placeIds';

  // Report fields
  static const String reportType = 'type';
  static const String reportPlaceId = 'placeId';
  static const String reportReviewId = 'reviewId';
  static const String reportUserId = 'userId';
  static const String reportMessage = 'message';
  static const String reportCreatedAt = 'createdAt';
  static const String reportStatus = 'status';
}
