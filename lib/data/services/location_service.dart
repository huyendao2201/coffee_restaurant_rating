import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../shared/exceptions/app_exception.dart';
import '../../domain/entities/place_entity.dart';

/// Location service for GPS and geocoding
class LocationService {
  /// Check if location service is enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Check and request location permission
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Request location permission
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Get current position
  Future<Position> getCurrentPosition() async {
    try {
      // Check if location service is enabled
      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw const LocationException(
          message: 'Dịch vụ vị trí chưa được bật',
          code: 'location_service_disabled',
        );
      }

      // Check permission
      var permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
        if (permission == LocationPermission.denied) {
          throw const LocationException(
            message: 'Quyền truy cập vị trí bị từ chối',
            code: 'permission_denied',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw const LocationException(
          message: 'Quyền truy cập vị trí bị từ chối vĩnh viễn. Vui lòng cấp quyền trong cài đặt.',
          code: 'permission_denied_forever',
        );
      }

      // Get position
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      if (e is LocationException) rethrow;
      throw LocationException(
        message: 'Không thể lấy vị trí hiện tại',
        originalError: e,
      );
    }
  }

  /// Get address from coordinates
  Future<String> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) {
        return 'Không xác định';
      }

      final place = placemarks.first;
      final parts = <String>[
        if (place.street?.isNotEmpty == true) place.street!,
        if (place.subLocality?.isNotEmpty == true) place.subLocality!,
        if (place.locality?.isNotEmpty == true) place.locality!,
        if (place.administrativeArea?.isNotEmpty == true)
          place.administrativeArea!,
      ];

      return parts.join(', ');
    } catch (e) {
      throw LocationException(
        message: 'Không thể lấy địa chỉ',
        originalError: e,
      );
    }
  }

  /// Get coordinates from address
  Future<LocationData> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isEmpty) {
        throw const LocationException(
          message: 'Không tìm thấy vị trí cho địa chỉ này',
          code: 'address_not_found',
        );
      }

      final location = locations.first;
      return LocationData(
        latitude: location.latitude,
        longitude: location.longitude,
      );
    } catch (e) {
      if (e is LocationException) rethrow;
      throw LocationException(
        message: 'Không thể tìm vị trí',
        originalError: e,
      );
    }
  }

  /// Calculate distance between two points in km
  double calculateDistance(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng) /
        1000;
  }

  /// Open location settings
  Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }

  /// Open app settings
  Future<bool> openAppSettings() async {
    return await Geolocator.openAppSettings();
  }
}
