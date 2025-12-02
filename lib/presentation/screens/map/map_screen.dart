import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/constants/app_constants.dart';
import '../../../shared/enums/place_category.dart';
import '../../../domain/entities/place_entity.dart';
import '../../viewmodels/place_viewmodel.dart';
import '../../widgets/common/app_loading.dart';

/// Map screen providers
final mapControllerProvider = StateProvider<MapController?>((ref) => null);
final selectedPlaceProvider = StateProvider<PlaceEntity?>((ref) => null);
final mapCategoryFilterProvider = StateProvider<PlaceCategory?>((ref) => null);
final mapRatingFilterProvider = StateProvider<double?>((ref) => null);
final currentLocationProvider = StateProvider<LatLng?>((ref) => null);

/// Map screen using OpenStreetMap (Leaflet)
class MapScreen extends ConsumerStatefulWidget {
  final double? initialLat;
  final double? initialLng;
  final String? highlightPlaceId;

  const MapScreen({
    super.key,
    this.initialLat,
    this.initialLng,
    this.highlightPlaceId,
  });

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> with TickerProviderStateMixin {
  late MapController _mapController;
  late LatLng _initialCenter;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _initialCenter = LatLng(
      widget.initialLat ?? AppConstants.defaultLatitude,
      widget.initialLng ?? AppConstants.defaultLongitude,
    );

    // Setup pulse animation for current location marker
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mapControllerProvider.notifier).state = _mapController;
      _loadPlacesAndHighlight();
      _getCurrentLocation(); // Get current location on init
    });
  }
  
  Future<void> _loadPlacesAndHighlight() async {
    await ref.read(placesViewModelProvider.notifier).loadPlaces(
          isApproved: true,
          refresh: true,
        );
    
    // Highlight place after places are loaded
    if (widget.highlightPlaceId != null) {
      _highlightPlace(widget.highlightPlaceId!);
    }
  }
  
  void _highlightPlace(String placeId) {
    final places = ref.read(placesViewModelProvider).places;
    final place = places.where((p) => p.id == placeId).firstOrNull;
    if (place != null) {
      ref.read(selectedPlaceProvider.notifier).state = place;
      // Delay để đảm bảo map đã render
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _mapController.move(LatLng(place.latitude, place.longitude), 16);
        }
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  /// Get current location silently on init
  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      ref.read(currentLocationProvider.notifier).state = LatLng(
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      debugPrint('Error getting current location: $e');
    }
  }

  /// Build current location marker with pulse animation
  Marker? _buildCurrentLocationMarker(LatLng? currentLocation) {
    if (currentLocation == null) return null;

    return Marker(
      point: currentLocation,
      width: 80,
      height: 80,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Pulse circle (outer)
              Container(
                width: 80 * _pulseAnimation.value,
                height: 80 * _pulseAnimation.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(
                    alpha: 0.3 * (1 - _pulseAnimation.value),
                  ),
                ),
              ),
              // Accuracy circle (middle)
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              // Center dot
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Marker> _buildMarkers(List<PlaceEntity> places, PlaceEntity? selectedPlace) {
    return places.map((place) {
      final isSelected = selectedPlace?.id == place.id;
      return Marker(
        point: LatLng(place.latitude, place.longitude),
        width: isSelected ? 50 : 40,
        height: isSelected ? 50 : 40,
        child: GestureDetector(
          onTap: () {
            ref.read(selectedPlaceProvider.notifier).state = place;
            _mapController.move(LatLng(place.latitude, place.longitude), _mapController.camera.zoom);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.error : AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white, 
                width: isSelected ? 3 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isSelected ? 0.5 : 0.3),
                  blurRadius: isSelected ? 8 : 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.store,
              color: Colors.white,
              size: isSelected ? 26 : 20,
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final placesState = ref.watch(placesViewModelProvider);
    final selectedPlace = ref.watch(selectedPlaceProvider);
    final categoryFilter = ref.watch(mapCategoryFilterProvider);
    final ratingFilter = ref.watch(mapRatingFilterProvider);
    final currentLocation = ref.watch(currentLocationProvider);

    // Apply filters
    var filteredPlaces = placesState.places;
    if (categoryFilter != null) {
      filteredPlaces = filteredPlaces.where((p) => p.category == categoryFilter).toList();
    }
    if (ratingFilter != null) {
      filteredPlaces = filteredPlaces.where((p) => p.avgRating >= ratingFilter).toList();
    }

    // Build all markers including current location
    final placeMarkers = _buildMarkers(filteredPlaces, selectedPlace);
    final currentLocationMarker = _buildCurrentLocationMarker(currentLocation);
    final allMarkers = [
      if (currentLocationMarker != null) currentLocationMarker,
      ...placeMarkers,
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bản đồ'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: categoryFilter != null || ratingFilter != null,
              child: const Icon(Icons.filter_list),
            ),
            onPressed: () => _showFilterSheet(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _goToCurrentLocation,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Flutter Map (OpenStreetMap)
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: AppConstants.defaultZoom,
              onTap: (_, __) {
                ref.read(selectedPlaceProvider.notifier).state = null;
              },
            ),
            children: [
              // OpenStreetMap tile layer
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.coffee_restaurant_rating',
              ),
              // Markers layer (includes current location + places)
              if (allMarkers.isNotEmpty)
                MarkerLayer(
                  markers: allMarkers,
                ),
            ],
          ),
          // Loading overlay
          if (placesState.isLoading && placesState.places.isEmpty)
            Container(
              color: Colors.white.withValues(alpha: 0.7),
              child: const AppLoading(),
            ),
          // Filter chips
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (categoryFilter != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text(categoryFilter.displayName),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () {
                          ref.read(mapCategoryFilterProvider.notifier).state = null;
                        },
                      ),
                    ),
                  if (ratingFilter != null)
                    Chip(
                      label: Text('≥ ${ratingFilter.toStringAsFixed(1)} ⭐'),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        ref.read(mapRatingFilterProvider.notifier).state = null;
                      },
                    ),
                ],
              ),
            ),
          ),
          // Place count
          Positioned(
            top: categoryFilter != null || ratingFilter != null ? 56 : 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Text(
                '${filteredPlaces.length} quán',
                style: AppTextStyles.labelMedium,
              ),
            ),
          ),
          // Selected place card
          if (selectedPlace != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: _PlaceInfoCard(
                place: selectedPlace,
                onTap: () => context.push('/place/${selectedPlace.id}'),
                onClose: () {
                  ref.read(selectedPlaceProvider.notifier).state = null;
                },
                onNavigate: () {
                  _mapController.move(
                    LatLng(selectedPlace.latitude, selectedPlace.longitude),
                    16,
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: selectedPlace == null
          ? FloatingActionButton(
              onPressed: _goToCurrentLocation,
              backgroundColor: AppColors.background,
              child: const Icon(Icons.my_location, color: AppColors.primary),
            )
          : null,
    );
  }

  void _showFilterSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _MapFilterSheet(ref: ref),
    );
  }

  Future<void> _goToCurrentLocation() async {
    try {
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Quyền vị trí bị từ chối')),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vui lòng bật quyền vị trí trong cài đặt')),
          );
        }
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final currentLatLng = LatLng(position.latitude, position.longitude);
      
      // Update current location provider
      ref.read(currentLocationProvider.notifier).state = currentLatLng;

      // Move map to current location
      _mapController.move(currentLatLng, 15.0);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể lấy vị trí hiện tại')),
        );
      }
      // Fallback to default location
      _mapController.move(_initialCenter, AppConstants.defaultZoom);
    }
  }
}

class _PlaceInfoCard extends StatelessWidget {
  final PlaceEntity place;
  final VoidCallback onTap;
  final VoidCallback onClose;
  final VoidCallback? onNavigate;

  const _PlaceInfoCard({
    required this.place,
    required this.onTap,
    required this.onClose,
    this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 80,
                  height: 80,
                  color: AppColors.surface,
                  child: place.images.isNotEmpty
                      ? Image.network(
                          place.images.first,
                          fit: BoxFit.cover,
                        )
                      : const Icon(
                          Icons.store,
                          size: 40,
                          color: AppColors.textTertiary,
                        ),
                ),
              ),
              const SizedBox(width: 16),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      place.name,
                      style: AppTextStyles.h4,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          place.avgRating.toStringAsFixed(1),
                          style: AppTextStyles.labelMedium,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${place.reviewCount} đánh giá)',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      place.address,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Actions
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: onClose,
                    color: AppColors.textTertiary,
                    iconSize: 20,
                  ),
                  if (onNavigate != null)
                    IconButton(
                      icon: const Icon(Icons.navigation),
                      onPressed: onNavigate,
                      color: AppColors.primary,
                      iconSize: 20,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Map filter bottom sheet
class _MapFilterSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _MapFilterSheet({required this.ref});

  @override
  ConsumerState<_MapFilterSheet> createState() => _MapFilterSheetState();
}

class _MapFilterSheetState extends ConsumerState<_MapFilterSheet> {
  PlaceCategory? _selectedCategory;
  double _minRating = 0;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.ref.read(mapCategoryFilterProvider);
    _minRating = widget.ref.read(mapRatingFilterProvider) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Bộ lọc', style: AppTextStyles.h3),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedCategory = null;
                    _minRating = 0;
                  });
                },
                child: const Text('Đặt lại'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Category filter
          Text('Loại hình', style: AppTextStyles.labelLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                label: const Text('Tất cả'),
                selected: _selectedCategory == null,
                onSelected: (_) => setState(() => _selectedCategory = null),
              ),
              ...PlaceCategory.values.map((category) {
                return FilterChip(
                  label: Text(category.displayName),
                  selected: _selectedCategory == category,
                  onSelected: (_) => setState(() => _selectedCategory = category),
                );
              }),
            ],
          ),
          const SizedBox(height: 24),
          // Rating filter
          Text('Đánh giá tối thiểu', style: AppTextStyles.labelLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _minRating,
                  min: 0,
                  max: 5,
                  divisions: 10,
                  label: _minRating == 0 ? 'Tất cả' : '≥ ${_minRating.toStringAsFixed(1)}',
                  onChanged: (value) => setState(() => _minRating = value),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: AppColors.warning, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      _minRating == 0 ? 'Tất cả' : '≥ ${_minRating.toStringAsFixed(1)}',
                      style: AppTextStyles.labelMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Apply button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.ref.read(mapCategoryFilterProvider.notifier).state = _selectedCategory;
                widget.ref.read(mapRatingFilterProvider.notifier).state = _minRating > 0 ? _minRating : null;
                Navigator.pop(context);
              },
              child: const Text('Áp dụng'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
