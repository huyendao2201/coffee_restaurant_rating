import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../data/providers/realtime_providers.dart';
import '../../../domain/entities/place_entity.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_error.dart';

/// My Places screen for owners
class MyPlacesScreen extends ConsumerStatefulWidget {
  const MyPlacesScreen({super.key});

  @override
  ConsumerState<MyPlacesScreen> createState() => _MyPlacesScreenState();
}

class _MyPlacesScreenState extends ConsumerState<MyPlacesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Vui lòng đăng nhập')),
      );
    }

    final placesAsync = ref.watch(realtimeOwnerPlacesProvider(user.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quán của tôi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/add-place'),
            tooltip: 'Thêm quán mới',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: placesAsync.when(
                data: (places) => Text('Tất cả (${places.length})'),
                loading: () => const Text('Tất cả'),
                error: (_, __) => const Text('Tất cả'),
              ),
            ),
            Tab(
              child: placesAsync.when(
                data: (places) {
                  final count = places.where((p) => p.isApproved).length;
                  return Text('Đã duyệt ($count)');
                },
                loading: () => const Text('Đã duyệt'),
                error: (_, __) => const Text('Đã duyệt'),
              ),
            ),
            Tab(
              child: placesAsync.when(
                data: (places) {
                  final count = places.where((p) => !p.isApproved).length;
                  return Text('Chờ duyệt ($count)');
                },
                loading: () => const Text('Chờ duyệt'),
                error: (_, __) => const Text('Chờ duyệt'),
              ),
            ),
          ],
        ),
      ),
      body: placesAsync.when(
        data: (places) {
          if (places.isEmpty) {
            return _buildEmptyState();
          }

          final approvedPlaces = places.where((p) => p.isApproved).toList();
          final pendingPlaces = places.where((p) => !p.isApproved).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildPlacesList(places),
              approvedPlaces.isEmpty
                  ? _buildEmptyTab('Chưa có quán nào được duyệt')
                  : _buildPlacesList(approvedPlaces),
              pendingPlaces.isEmpty
                  ? _buildEmptyTab('Không có quán nào đang chờ duyệt')
                  : _buildPlacesList(pendingPlaces),
            ],
          );
        },
        loading: () => const AppLoading(),
        error: (error, _) => AppError(
          message: error.toString(),
          onRetry: () => ref.invalidate(realtimeOwnerPlacesProvider(user!.id)),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-place'),
        icon: const Icon(Icons.add),
        label: const Text('Thêm quán'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.store_outlined,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text('Chưa có quán nào', style: AppTextStyles.h4),
            const SizedBox(height: 8),
            Text(
              'Bạn chưa đề xuất quán nào.\nHãy thêm quán đầu tiên của bạn!',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.push('/add-place'),
              icon: const Icon(Icons.add),
              label: const Text('Thêm quán mới'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTab(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlacesList(List<PlaceEntity> places) {
    return RefreshIndicator(
      onRefresh: () async {
        final user = ref.read(currentUserProvider);
        if (user != null) {
          ref.invalidate(realtimeOwnerPlacesProvider(user.id));
        }
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: places.length,
        itemBuilder: (context, index) {
          final place = places[index];
          return _PlaceCard(place: place);
        },
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final PlaceEntity place;

  const _PlaceCard({required this.place});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/place/${place.id}'),
        child: Row(
          children: [
            // Image
            SizedBox(
              width: 100,
              height: 100,
              child: place.images.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: place.images.first,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: AppColors.surface,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: AppColors.surface,
                        child: const Icon(Icons.store, color: AppColors.textTertiary),
                      ),
                    )
                  : Container(
                      color: AppColors.surface,
                      child: const Icon(Icons.store, size: 40, color: AppColors.textTertiary),
                    ),
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            place.name,
                            style: AppTextStyles.labelLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: place.isApproved
                                ? AppColors.success.withValues(alpha: 0.1)
                                : AppColors.warning.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            place.isApproved ? 'Đã duyệt' : 'Chờ duyệt',
                            style: AppTextStyles.caption.copyWith(
                              color: place.isApproved ? AppColors.success : AppColors.warning,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      place.address,
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: AppColors.warning),
                        const SizedBox(width: 4),
                        Text(
                          place.avgRating.toStringAsFixed(1),
                          style: AppTextStyles.labelSmall,
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.rate_review_outlined, size: 16, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          '${place.reviewCount} đánh giá',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
