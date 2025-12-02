import 'package:cloud_firestore/cloud_firestore.dart';

/// Seed data for testing - sử dụng UID thực
class SeedData {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // UID thực từ Firebase Auth
  static const String ownerUid = 'LhawdEnpcDRkhPfAYk65xbD8NLD2';

  /// Seed all data
  static Future<void> seedAll() async {
    print('🌱 Starting seed data...');
    
    await seedPlaces();
    await seedReviews();
    
    print('✅ Seed data completed!');
  }

  /// Seed places
  static Future<void> seedPlaces() async {
    print('🏪 Seeding places...');
    
    final places = [
      {
        'name': 'The Coffee House - Nguyễn Huệ',
        'address': '86-88 Cao Thắng, Quận 3, TP.HCM',
        'location': const GeoPoint(10.7769, 106.6869),
        'images': [
          'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800',
          'https://images.unsplash.com/photo-1559305616-3f99cd43e353?w=800',
        ],
        'ownerId': ownerUid,
        'category': 'coffee',
        'description': 'Không gian yên tĩnh, thích hợp làm việc và học tập.',
        'phone': '028 7300 8088',
        'openingHours': '07:00 - 22:00',
        'avgRating': 4.5,
        'reviewCount': 128,
        'isApproved': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Highlands Coffee - Landmark 81',
        'address': 'Tầng 1, Landmark 81, Bình Thạnh, TP.HCM',
        'location': const GeoPoint(10.7950, 106.7220),
        'images': [
          'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
        ],
        'ownerId': ownerUid,
        'category': 'coffee',
        'description': 'View đẹp nhìn ra sông Sài Gòn.',
        'phone': '028 3636 6688',
        'openingHours': '07:00 - 23:00',
        'avgRating': 4.3,
        'reviewCount': 256,
        'isApproved': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Phúc Long Coffee & Tea',
        'address': '325 Lý Tự Trọng, Quận 1, TP.HCM',
        'location': const GeoPoint(10.7731, 106.6942),
        'images': [
          'https://images.unsplash.com/photo-1442512595331-e89e73853f31?w=800',
        ],
        'ownerId': ownerUid,
        'category': 'coffee',
        'description': 'Trà sữa và cà phê chất lượng.',
        'phone': '028 3822 8899',
        'openingHours': '07:30 - 22:30',
        'avgRating': 4.2,
        'reviewCount': 89,
        'isApproved': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Starbucks Reserve - Nguyễn Du',
        'address': '76 Nguyễn Du, Quận 1, TP.HCM',
        'location': const GeoPoint(10.7823, 106.7012),
        'images': [
          'https://images.unsplash.com/photo-1453614512568-c4024d13c247?w=800',
        ],
        'ownerId': ownerUid,
        'category': 'coffee',
        'description': 'Cà phê cao cấp, không gian sang trọng.',
        'phone': '028 3824 8899',
        'openingHours': '06:30 - 23:00',
        'avgRating': 4.7,
        'reviewCount': 312,
        'isApproved': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Nhà hàng Cơm Niêu Sài Gòn',
        'address': '59 Hồ Xuân Hương, Quận 3, TP.HCM',
        'location': const GeoPoint(10.7845, 106.6912),
        'images': [
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
        ],
        'ownerId': ownerUid,
        'category': 'restaurant',
        'description': 'Ẩm thực Việt Nam truyền thống.',
        'phone': '028 3930 1234',
        'openingHours': '10:00 - 22:00',
        'avgRating': 4.4,
        'reviewCount': 178,
        'isApproved': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Pizza 4Ps - Hai Bà Trưng',
        'address': '8 Thủ Khoa Huân, Quận 1, TP.HCM',
        'location': const GeoPoint(10.7756, 106.7023),
        'images': [
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        ],
        'ownerId': ownerUid,
        'category': 'restaurant',
        'description': 'Pizza Nhật Bản với nguyên liệu tươi ngon.',
        'phone': '028 3622 0500',
        'openingHours': '10:00 - 22:00',
        'avgRating': 4.6,
        'reviewCount': 423,
        'isApproved': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (final place in places) {
      await _firestore.collection('places').add(place);
    }
    
    print('✅ Seeded ${places.length} places');
  }

  /// Seed reviews
  static Future<void> seedReviews() async {
    print('⭐ Seeding reviews...');
    
    final placesSnapshot = await _firestore
        .collection('places')
        .where('isApproved', isEqualTo: true)
        .limit(5)
        .get();

    if (placesSnapshot.docs.isEmpty) {
      print('⚠️ No places found to add reviews');
      return;
    }

    final reviewTemplates = [
      {
        'userId': ownerUid,
        'userName': 'Demo User',
        'userAvatar': 'https://i.pravatar.cc/150?img=1',
        'rating': 5.0,
        'comment': 'Quán rất đẹp, nhân viên phục vụ nhiệt tình!',
        'images': <String>[],
      },
      {
        'userId': ownerUid,
        'userName': 'Demo User',
        'userAvatar': 'https://i.pravatar.cc/150?img=1',
        'rating': 4.0,
        'comment': 'Không gian thoáng mát, wifi mạnh.',
        'images': <String>[],
      },
      {
        'userId': ownerUid,
        'userName': 'Demo User',
        'userAvatar': 'https://i.pravatar.cc/150?img=1',
        'rating': 5.0,
        'comment': 'Tuyệt vời! Sẽ quay lại.',
        'images': <String>[],
      },
    ];

    int reviewIndex = 0;
    for (final placeDoc in placesSnapshot.docs) {
      final review = {
        ...reviewTemplates[reviewIndex % reviewTemplates.length],
        'placeId': placeDoc.id,
        'createdAt': FieldValue.serverTimestamp(),
      };
      
      await _firestore.collection('reviews').add(review);
      reviewIndex++;
    }
    
    print('✅ Seeded ${placesSnapshot.docs.length} reviews');
  }

  /// Clear all data
  static Future<void> clearAll() async {
    print('🗑️ Clearing all data...');
    
    final collections = ['reviews', 'places', 'favorites', 'reports'];
    
    for (final collection in collections) {
      final docs = await _firestore.collection(collection).get();
      for (final doc in docs.docs) {
        await doc.reference.delete();
      }
    }
    
    print('✅ All data cleared!');
  }
}
