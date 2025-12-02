import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../domain/entities/place_entity.dart';
import '../../viewmodels/place_viewmodel.dart';
import '../../viewmodels/favorite_viewmodel.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_error.dart';
import '../../widgets/place/place_card.dart';
import 'dart:math' as math;

/// Nearby places screen - shows places sorted by distance
class NearbyScreen extends ConsumerStatefulWidget {
  const NearbyScreen({super.key});

  @override
  ConsumerState<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends ConsumerState<NearbyScreen> {
  Position? _currentPosition;
  bool _isLoadingLocation = true;
  String? _locationError;
  double _maxDistance = 5.0; // km

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });

    try {
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationError = 'Quyền vị trí bị từ chối';
            _isLoadingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError = 'Quyền vị trí bị từ chối vĩnh viễn. Vui lòng bật trong cài đặt.';
          _isLoadingLocation = false;
        });
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });

      // Load places
      ref.read(placesViewModelProvider.notifier).loadPlaces(
        isApproved: true,
        refresh: true,
      );
    } catch (e) {
      setState(() {
        _locationError = 'Không thể lấy vị trí: $e';
        _isLoadingLocation = false;
      });
    }
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // km
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * math.pi / 180;
  }

  List<MapEntry<PlaceEntity, double>> _getNearbyPlaces(List<PlaceEntity> places) {
    if (_currentPosition == null) return [];

    final placesWithDistance = places.map((place) {
      final distance = _calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        place.latitude,
        place.longitude,
      );
      return MapEntry(place, distance);
    }).where((entry) => entry.value <= _maxDistance).toList();

    placesWithDistance.sort((a, b) => a.value.compareTo(b.value));
    return placesWithDistance;
  }

  String _formatDistance(double distance) {
    if (distance < 1) {
      return '${(distance * 1000).toInt()} m';
    }
    return '${distance.toStringAsFixed(1)} km';
  }

  @override
  Widget build(BuildContext context) {
    final placesState = ref.watch(placesViewModelProvider);
    final favoritesState = ref.watch(favoritesViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quán gần đây'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _getCurrentLocation,
          ),
          PopupMenuButton<double>(
            icon: const Icon(Icons.tune),
            onSelected: (value) {
              setState(() => _maxDistance = value);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 1.0,
                child: Row(
                  children: [
                    if (_maxDistance == 1.0) const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Trong 1 km'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 2.0,
                child: Row(
                  children: [
                    if (_maxDistance == 2.0) const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Trong 2 km'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 5.0,
                child: Row(
                  children: [
                    if (_maxDistance == 5.0) const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Trong 5 km'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 10.0,
                child: Row(
                  children: [
                    if (_maxDistance == 10.0) const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Trong 10 km'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 50.0,
                child: Row(
                  children: [
                    if (_maxDistance == 50.0) const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Trong 50 km'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(placesState, favoritesState),
    );
  }

  Widget _buildBody(PlacesState placesState, FavoritesState favoritesState) {
    if (_isLoadingLocation) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppLoading(size: 40),
            SizedBox(height: 16),
            Text('Đang lấy vị trí của bạn...'),
          ],
        ),
      );
    }

    if (_locationError != null) {
      return AppError(
        message: _locationError!,
        onRetry: _getCurrentLocation,
      );
    }

    if (placesState.isLoading && placesState.places.isEmpty) {
      return const AppLoading();
    }

    if (placesState.error != null && placesState.places.isEmpty) {
      return AppError(
        message: placesState.error!,
        onRetry: () => ref.read(placesViewModelProvider.notifier).refresh(),
      );
    }

    final nearbyPlaces = _getNearbyPlaces(placesState.places);

    if (nearbyPlaces.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Không có quán nào trong ${_maxDistance.toInt()} km',
              style: AppTextStyles.bodyLarge,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                setState(() => _maxDistance = 50.0);
              },
              child: const Text('Mở rộng phạm vi tìm kiếm'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await _getCurrentLocation();
      },
      child: Column(
        children: [
          // Location info
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Row(
              children: [
                const Icon(Icons.location_on, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vị trí của bạn',
                        style: AppTextStyles.labelMedium,
                      ),
                      Text(
                        '${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${nearbyPlaces.length} quán trong ${_maxDistance.toInt()} km',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Places list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: nearbyPlaces.length,
              itemBuilder: (context, index) {
                final entry = nearbyPlaces[index];
                final place = entry.key;
                final distance = entry.value;
                final isFavorite = favoritesState.favoriteIds.contains(place.id);

                return Column(
                  children: [
                    // Distance badge
                    if (index == 0 || 
                        _getDistanceCategory(nearbyPlaces[index - 1].value) != 
                        _getDistanceCategory(distance))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, top: 8),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _getDistanceCategory(distance),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Place card with distance
                    Stack(
                      children: [
                        PlaceCard(
                          place: place,
                          isFavorite: isFavorite,
                          onTap: () => context.push('/place/${place.id}'),
                          onFavorite: () {
                            ref
                                .read(favoritesViewModelProvider.notifier)
                                .toggleFavorite(place.id);
                          },
                        ),
                        // Distance badge on card
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.directions_walk,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _formatDistance(distance),
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getDistanceCategory(double distance) {
    if (distance < 0.5) return 'Rất gần (< 500m)';
    if (distance < 1) return 'Gần (< 1 km)';
    if (distance < 2) return '1 - 2 km';
    if (distance < 5) return '2 - 5 km';
    return '> 5 km';
  }
}
