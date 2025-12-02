import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../data/providers/local_providers.dart';
import '../../../data/local/models/recently_viewed_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/place_viewmodel.dart';
import '../../viewmodels/review_viewmodel.dart';
import '../../viewmodels/favorite_viewmodel.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_error.dart';
import '../../widgets/common/rating_bar.dart';
import '../../widgets/review/review_card.dart';

/// Place detail screen
class PlaceDetailScreen extends ConsumerWidget {
  final String placeId;

  const PlaceDetailScreen({super.key, required this.placeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeState = ref.watch(placeDetailViewModelProvider(placeId));
    final reviewsState = ref.watch(reviewsViewModelProvider(placeId));
    final user = ref.watch(currentUserProvider);
    final isFavorite = ref.watch(isFavoriteProvider(placeId));

    if (placeState.isLoading) {
      return const Scaffold(body: AppLoading());
    }

    if (placeState.error != null) {
      return Scaffold(
        body: AppError(
          message: placeState.error!,
          onRetry: () => ref
              .read(placeDetailViewModelProvider(placeId).notifier)
              .loadPlace(placeId),
        ),
      );
    }

    final place = placeState.place;
    if (place == null) {
      return const Scaffold(
        body: AppError(message: 'Không tìm thấy quán'),
      );
    }

    // Save to recently viewed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recentlyViewedNotifierProvider.notifier).addPlace(
        RecentlyViewedModel(
          placeId: place.id,
          placeName: place.name,
          placeImage: place.images.isNotEmpty ? place.images.first : null,
          placeAddress: place.address,
          avgRating: place.avgRating,
          viewedAt: DateTime.now(),
          category: place.category.name,
        ),
      );
    });

    final isOwner = user?.id == place.ownerId;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App bar with image
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.background.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back),
              ),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.background.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? AppColors.error : null,
                  ),
                ),
                onPressed: () {
                  ref
                      .read(favoritesViewModelProvider.notifier)
                      .toggleFavorite(placeId);
                },
              ),
              if (isOwner)
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.background.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit),
                  ),
                  onPressed: () => context.push('/place/$placeId/edit'),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: place.images.isNotEmpty
                  ? PageView.builder(
                      itemCount: place.images.length,
                      itemBuilder: (context, index) {
                        return CachedNetworkImage(
                          imageUrl: place.images[index],
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppColors.shimmerBase,
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppColors.surface,
                            child: const Icon(Icons.image_not_supported),
                          ),
                        );
                      },
                    )
                  : Container(
                      color: AppColors.surface,
                      child: const Icon(
                        Icons.store,
                        size: 80,
                        color: AppColors.textTertiary,
                      ),
                    ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      place.category.displayName,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Name
                  Text(place.name, style: AppTextStyles.h2),
                  const SizedBox(height: 8),
                  // Rating
                  RatingBar(
                    rating: place.avgRating,
                    reviewCount: place.reviewCount,
                    size: 20,
                  ),
                  const SizedBox(height: 16),
                  // Address
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    text: place.address,
                  ),
                  if (place.phone != null) ...[
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      text: place.phone!,
                    ),
                  ],
                  if (place.description != null) ...[
                    const SizedBox(height: 16),
                    Text('Mô tả', style: AppTextStyles.h4),
                    const SizedBox(height: 8),
                    Text(
                      place.description!,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 24),
                  // Map and directions
                  Row(
                    children: [
                      // Map preview
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push(
                            '/map',
                            extra: {
                              'lat': place.latitude, 
                              'lng': place.longitude,
                              'placeId': place.id,
                            },
                          ),
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.map, size: 32, color: AppColors.primary),
                                SizedBox(height: 4),
                                Text('Xem bản đồ', style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Directions button
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push(
                            '/directions',
                            extra: {
                              'destLat': place.latitude,
                              'destLng': place.longitude,
                              'destName': place.name,
                            },
                          ),
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.directions, size: 32, color: AppColors.primary),
                                SizedBox(height: 4),
                                Text('Chỉ đường', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Reviews section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Đánh giá (${place.reviewCount})',
                        style: AppTextStyles.h4,
                      ),
                      if (user != null && !isOwner)
                        TextButton.icon(
                          onPressed: () =>
                              context.push('/place/$placeId/review'),
                          icon: const Icon(Icons.rate_review, size: 18),
                          label: const Text('Viết đánh giá'),
                        ),
                    ],
                  ),
                  // Nút đánh giá lớn khi chưa có review
                  if (user != null && !isOwner && reviewsState.reviews.isEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.rate_review_outlined,
                            size: 48,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Hãy là người đầu tiên đánh giá!',
                            style: AppTextStyles.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Chia sẻ trải nghiệm của bạn về quán này',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => context.push('/place/$placeId/review'),
                            icon: const Icon(Icons.star),
                            label: const Text('Viết đánh giá ngay'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Reviews list
          if (reviewsState.isLoading && reviewsState.reviews.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: AppLoading(size: 24),
              ),
            )
          else if (reviewsState.reviews.isEmpty && (user == null || isOwner))
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'Chưa có đánh giá nào',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final review = reviewsState.reviews[index];
                  final canEdit = user?.id == review.userId;

                  return ReviewCard(
                    review: review,
                    isOwner: isOwner,
                    canEdit: canEdit,
                    onEdit: canEdit
                        ? () => context.push(
                              '/place/$placeId/review',
                              extra: review,
                            )
                        : null,
                    onDelete: canEdit
                        ? () => _showDeleteDialog(context, ref, review.id)
                        : null,
                    onReply: isOwner
                        ? () => _showReplyDialog(context, ref, review.id)
                        : null,
                  );
                },
                childCount: reviewsState.reviews.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      // Write review button (primary action)
      floatingActionButton: user != null && !isOwner
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Report button
                FloatingActionButton.small(
                  heroTag: 'report',
                  onPressed: () => context.push(
                    '/report',
                    extra: {
                      'placeId': placeId,
                      'placeName': place.name,
                    },
                  ),
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.textSecondary,
                  child: const Icon(Icons.flag_outlined),
                ),
                const SizedBox(height: 12),
                // Review button
                FloatingActionButton.extended(
                  heroTag: 'review',
                  onPressed: () => context.push('/place/$placeId/review'),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.rate_review),
                  label: const Text('Viết đánh giá'),
                ),
              ],
            )
          : null,
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, String reviewId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa đánh giá'),
        content: const Text('Bạn có chắc muốn xóa đánh giá này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(reviewsViewModelProvider(placeId).notifier)
                  .deleteReview(reviewId);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _showReplyDialog(BuildContext context, WidgetRef ref, String reviewId) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Trả lời đánh giá'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Nhập nội dung trả lời...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                ref
                    .read(reviewsViewModelProvider(placeId).notifier)
                    .addOwnerReply(reviewId, controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Gửi'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
