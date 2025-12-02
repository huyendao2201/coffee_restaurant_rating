import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/enums/place_category.dart';
import '../../../data/providers/realtime_providers.dart';
import '../../../data/providers/local_providers.dart';
import '../../../data/providers/notification_providers.dart';
import '../../../data/local/models/recently_viewed_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/favorite_viewmodel.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_error.dart';
import '../../widgets/place/place_card.dart';

/// Home screen
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

/// Home filter providers
final homeRatingFilterProvider = StateProvider<double?>((ref) => null);
final homeSortByProvider = StateProvider<String>((ref) => 'newest');

/// Selected category provider for home screen
final homeSelectedCategoryProvider = StateProvider<PlaceCategory?>((ref) => null);

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategorySelected(PlaceCategory? category) {
    ref.read(homeSelectedCategoryProvider.notifier).state = category;
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _HomeFilterSheet(
        onApply: (rating, sortBy) {
          ref.read(homeRatingFilterProvider.notifier).state = rating;
          ref.read(homeSortByProvider.notifier).state = sortBy;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final selectedCategory = ref.watch(homeSelectedCategoryProvider);
    final placesAsync = ref.watch(realtimePlacesProvider(selectedCategory));
    final favoriteIds = ref.watch(realtimeFavoriteIdsProvider);
    final ratingFilter = ref.watch(homeRatingFilterProvider);
    final sortBy = ref.watch(homeSortByProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(realtimePlacesProvider(selectedCategory));
          },
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Greeting
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Xin chào${user != null ? ', ${user.name}' : ''}!',
                                style: AppTextStyles.h3,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Khám phá quán ngon hôm nay',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              // Notification bell
                              _NotificationBell(
                                onTap: () => context.push('/notifications'),
                              ),
                              const SizedBox(width: 12),
                              // Profile avatar
                              GestureDetector(
                                onTap: () => context.push('/profile'),
                                child: CircleAvatar(
                                  radius: 24,
                                  backgroundColor: AppColors.surface,
                                  backgroundImage: user?.avatar != null
                                      ? NetworkImage(user!.avatar!)
                                      : null,
                                  child: user?.avatar == null
                                      ? const Icon(
                                          Icons.person,
                                          color: AppColors.textTertiary,
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Search bar
                      GestureDetector(
                        onTap: () => context.push('/search'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search,
                                color: AppColors.textTertiary,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Tìm kiếm quán...',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Categories
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _CategoryChip(
                        label: 'Tất cả',
                        isSelected: selectedCategory == null,
                        onTap: () => _onCategorySelected(null),
                      ),
                      ...PlaceCategory.values.map((category) {
                        return _CategoryChip(
                          label: category.displayName,
                          isSelected: selectedCategory == category,
                          onTap: () => _onCategorySelected(category),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              // Recently Viewed Section
              _RecentlyViewedSection(),
              // Quick actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.near_me,
                          label: 'Gần đây',
                          onTap: () => context.push('/nearby'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.map,
                          label: 'Bản đồ',
                          onTap: () => context.push('/map'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.favorite,
                          label: 'Yêu thích',
                          onTap: () => context.push('/favorites'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              // Section title with filter button
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedCategory?.displayName ?? 'Tất cả quán',
                              style: AppTextStyles.h3,
                            ),
                            placesAsync.when(
                              data: (places) => Text(
                                '${places.length} quán',
                                style: AppTextStyles.caption,
                              ),
                              loading: () => const SizedBox.shrink(),
                              error: (_, __) => const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showFilterSheet(context),
                        icon: Badge(
                          isLabelVisible: ratingFilter != null || sortBy != 'newest',
                          child: const Icon(Icons.tune),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Active filters
              if (ratingFilter != null || sortBy != 'newest')
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        if (ratingFilter != null)
                          Chip(
                            label: Text('≥ ${ratingFilter.toStringAsFixed(1)} ⭐'),
                            deleteIcon: const Icon(Icons.close, size: 18),
                            onDeleted: () {
                              ref.read(homeRatingFilterProvider.notifier).state = null;
                            },
                          ),
                        if (sortBy != 'newest')
                          Chip(
                            label: Text(_getSortLabel(sortBy)),
                            deleteIcon: const Icon(Icons.close, size: 18),
                            onDeleted: () {
                              ref.read(homeSortByProvider.notifier).state = 'newest';
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              // Places list - Real-time
              placesAsync.when(
                data: (places) {
                  // Apply filters and sorting
                  var filteredPlaces = places.toList();
                  if (ratingFilter != null) {
                    filteredPlaces = filteredPlaces.where((p) => p.avgRating >= ratingFilter).toList();
                  }
                  
                  // Apply sorting
                  switch (sortBy) {
                    case 'rating':
                      filteredPlaces.sort((a, b) => b.avgRating.compareTo(a.avgRating));
                      break;
                    case 'reviews':
                      filteredPlaces.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
                      break;
                    case 'name':
                      filteredPlaces.sort((a, b) => a.name.compareTo(b.name));
                      break;
                    default: // newest
                      filteredPlaces.sort((a, b) => b.createdAt.compareTo(a.createdAt));
                  }

                  if (filteredPlaces.isEmpty) {
                    return const SliverFillRemaining(
                      child: Center(
                        child: Text('Không có quán nào'),
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final place = filteredPlaces[index];
                        final isFavorite = favoriteIds.when(
                          data: (ids) => ids.contains(place.id),
                          loading: () => false,
                          error: (_, __) => false,
                        );

                        return PlaceCard(
                          place: place,
                          isFavorite: isFavorite,
                          onTap: () => context.push('/place/${place.id}'),
                          onFavorite: () {
                            ref
                                .read(favoritesViewModelProvider.notifier)
                                .toggleFavorite(place.id);
                          },
                        );
                      },
                      childCount: filteredPlaces.length,
                    ),
                  );
                },
                loading: () => const SliverFillRemaining(
                  child: AppLoading(),
                ),
                error: (error, _) => SliverFillRemaining(
                  child: AppError(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(realtimePlacesProvider(selectedCategory)),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
    );
  }

  String _getSortLabel(String sortBy) {
    switch (sortBy) {
      case 'rating':
        return 'Đánh giá cao';
      case 'reviews':
        return 'Nhiều đánh giá';
      case 'name':
        return 'Tên A-Z';
      default:
        return 'Mới nhất';
    }
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              color: isSelected ? AppColors.textOnPrimary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            Text(label, style: AppTextStyles.labelMedium),
          ],
        ),
      ),
    );
  }
}

/// Home filter bottom sheet
class _HomeFilterSheet extends StatefulWidget {
  final void Function(double? rating, String sortBy) onApply;

  const _HomeFilterSheet({required this.onApply});

  @override
  State<_HomeFilterSheet> createState() => _HomeFilterSheetState();
}

class _HomeFilterSheetState extends State<_HomeFilterSheet> {
  double _minRating = 0;
  String _sortBy = 'newest';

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
              Text('Bộ lọc & Sắp xếp', style: AppTextStyles.h3),
              TextButton(
                onPressed: () {
                  setState(() {
                    _minRating = 0;
                    _sortBy = 'newest';
                  });
                },
                child: const Text('Đặt lại'),
              ),
            ],
          ),
          const SizedBox(height: 20),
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
          // Sort by
          Text('Sắp xếp theo', style: AppTextStyles.labelLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Mới nhất'),
                selected: _sortBy == 'newest',
                onSelected: (_) => setState(() => _sortBy = 'newest'),
              ),
              ChoiceChip(
                label: const Text('Đánh giá cao'),
                selected: _sortBy == 'rating',
                onSelected: (_) => setState(() => _sortBy = 'rating'),
              ),
              ChoiceChip(
                label: const Text('Nhiều đánh giá'),
                selected: _sortBy == 'reviews',
                onSelected: (_) => setState(() => _sortBy = 'reviews'),
              ),
              ChoiceChip(
                label: const Text('Tên A-Z'),
                selected: _sortBy == 'name',
                onSelected: (_) => setState(() => _sortBy = 'name'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Apply button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(
                  _minRating > 0 ? _minRating : null,
                  _sortBy,
                );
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

/// Notification bell widget with badge
class _NotificationBell extends ConsumerWidget {
  final VoidCallback onTap;

  const _NotificationBell({required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
        ),
        child: Stack(
          children: [
            const Center(
              child: Icon(
                Icons.notifications_outlined,
                color: AppColors.textPrimary,
                size: 26,
              ),
            ),
            // Badge
            unreadCount.when(
              data: (count) => count > 0
                  ? Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          count > 9 ? '9+' : '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Recently viewed section widget
class _RecentlyViewedSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentlyViewed = ref.watch(recentlyViewedNotifierProvider);

    return recentlyViewed.when(
      data: (items) {
        if (items.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
        
        return SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Đã xem gần đây', style: AppTextStyles.labelLarge),
                    TextButton(
                      onPressed: () => context.push('/search'),
                      child: Text(
                        'Xem tất cả',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 140,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.take(10).length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _RecentlyViewedCard(
                      item: item,
                      onTap: () => context.push('/place/${item.placeId}'),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }
}

/// Recently viewed card widget
class _RecentlyViewedCard extends StatelessWidget {
  final RecentlyViewedModel item;
  final VoidCallback onTap;

  const _RecentlyViewedCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: item.placeImage != null
                  ? CachedNetworkImage(
                      imageUrl: item.placeImage!,
                      width: 120,
                      height: 80,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        width: 120,
                        height: 80,
                        color: AppColors.surface,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        width: 120,
                        height: 80,
                        color: AppColors.surface,
                        child: const Icon(Icons.store, color: AppColors.textTertiary),
                      ),
                    )
                  : Container(
                      width: 120,
                      height: 80,
                      color: AppColors.border,
                      child: const Icon(Icons.store, color: AppColors.textTertiary),
                    ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.placeName,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 12, color: AppColors.warning),
                      const SizedBox(width: 2),
                      Text(
                        item.avgRating.toStringAsFixed(1),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
