/// Place categories
enum PlaceCategory {
  coffee,
  restaurant,
  cafe,
  bakery,
  bar,
  fastFood,
  other;

  /// Get display name in Vietnamese
  String get displayName {
    switch (this) {
      case PlaceCategory.coffee:
        return 'Quán cà phê';
      case PlaceCategory.restaurant:
        return 'Nhà hàng';
      case PlaceCategory.cafe:
        return 'Quán ăn';
      case PlaceCategory.bakery:
        return 'Tiệm bánh';
      case PlaceCategory.bar:
        return 'Quán bar';
      case PlaceCategory.fastFood:
        return 'Đồ ăn nhanh';
      case PlaceCategory.other:
        return 'Khác';
    }
  }

  /// Get icon name
  String get iconName {
    switch (this) {
      case PlaceCategory.coffee:
        return 'coffee';
      case PlaceCategory.restaurant:
        return 'restaurant';
      case PlaceCategory.cafe:
        return 'local_dining';
      case PlaceCategory.bakery:
        return 'bakery_dining';
      case PlaceCategory.bar:
        return 'local_bar';
      case PlaceCategory.fastFood:
        return 'fastfood';
      case PlaceCategory.other:
        return 'store';
    }
  }

  /// Parse from string
  static PlaceCategory fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'coffee':
        return PlaceCategory.coffee;
      case 'restaurant':
        return PlaceCategory.restaurant;
      case 'cafe':
        return PlaceCategory.cafe;
      case 'bakery':
        return PlaceCategory.bakery;
      case 'bar':
        return PlaceCategory.bar;
      case 'fastfood':
      case 'fast_food':
        return PlaceCategory.fastFood;
      default:
        return PlaceCategory.other;
    }
  }
}
