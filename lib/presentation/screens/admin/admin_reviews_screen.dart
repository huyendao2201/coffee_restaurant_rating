import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/utils/snackbar_utils.dart';
import '../../../domain/entities/review_entity.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_error.dart';

/// All reviews stream provider for admin
final adminReviewsProvider = StreamProvider<List<ReviewEntity>>((ref) {
  return FirebaseFirestore.instance
      .collection('reviews')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return ReviewEntity(
              id: doc.id,
              placeId: data['placeId'] ?? '',
              userId: data['userId'] ?? '',
              userName: data['userName'],
              userAvatar: data['userAvatar'],
              rating: (data['rating'] ?? 0).toDouble(),
              comment: data['comment'] ?? '',
              images: List<String>.from(data['images'] ?? []),
              createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              ownerReply: data['ownerReply'],
              ownerReplyAt: (data['ownerReplyAt'] as Timestamp?)?.toDate(),
            );
          }).toList());
});

/// Admin Reviews screen with full CRUD
class AdminReviewsScreen extends ConsumerStatefulWidget {
  const AdminReviewsScreen({super.key});

  @override
  ConsumerState<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends ConsumerState<AdminReviewsScreen> {
  String _searchQuery = '';
  String _filterRating = 'all'; // all, low (1-2), medium (3), high (4-5)
  String _filterReply = 'all'; // all, with_reply, no_reply
  String _sortBy = 'newest';

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(adminReviewsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quản lý đánh giá'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm đánh giá...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: () => _showFilterDialog(),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Tất cả',
                      selected: _filterRating == 'all',
                      onSelected: () => setState(() => _filterRating = 'all'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '⭐ 1-2 (Thấp)',
                      selected: _filterRating == 'low',
                      onSelected: () => setState(() => _filterRating = 'low'),
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '⭐ 3 (Trung bình)',
                      selected: _filterRating == 'medium',
                      onSelected: () => setState(() => _filterRating = 'medium'),
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '⭐ 4-5 (Cao)',
                      selected: _filterRating == 'high',
                      onSelected: () => setState(() => _filterRating = 'high'),
                      color: AppColors.success,
                    ),
                    if (_filterReply != 'all' || _sortBy != 'newest') ...[
                      const SizedBox(width: 8),
                      const VerticalDivider(width: 1),
                      const SizedBox(width: 8),
                      if (_filterReply != 'all')
                        Chip(
                          label: Text(_filterReply == 'with_reply' ? 'Có phản hồi' : 'Chưa phản hồi'),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () => setState(() => _filterReply = 'all'),
                        ),
                      if (_sortBy != 'newest')
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Chip(
                            label: Text(_getSortLabel(_sortBy)),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () => setState(() => _sortBy = 'newest'),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      body: reviewsAsync.when(
        data: (reviews) {
          // Apply all filters
          var filteredReviews = _applyFilters(reviews);

          if (filteredReviews.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredReviews.length,
            itemBuilder: (context, index) {
              final review = filteredReviews[index];
              return _ReviewAdminCard(
                review: review,
                onViewPlace: () => context.push('/place/${review.placeId}'),
                onDelete: () => _deleteReview(review),
                onDeleteReply: review.ownerReply != null
                    ? () => _deleteOwnerReply(review.id)
                    : null,
              );
            },
          );
        },
        loading: () => const AppLoading(),
        error: (error, _) => AppError(
          message: error.toString(),
          onRetry: () => ref.invalidate(adminReviewsProvider),
        ),
      ),
    );
  }

  List<ReviewEntity> _applyFilters(List<ReviewEntity> reviews) {
    var filtered = reviews.toList();

    // Search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((r) =>
          r.comment.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (r.userName?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)).toList();
    }

    // Rating filter
    switch (_filterRating) {
      case 'low':
        filtered = filtered.where((r) => r.rating <= 2).toList();
        break;
      case 'medium':
        filtered = filtered.where((r) => r.rating > 2 && r.rating < 4).toList();
        break;
      case 'high':
        filtered = filtered.where((r) => r.rating >= 4).toList();
        break;
    }

    // Reply filter
    switch (_filterReply) {
      case 'with_reply':
        filtered = filtered.where((r) => r.ownerReply != null).toList();
        break;
      case 'no_reply':
        filtered = filtered.where((r) => r.ownerReply == null).toList();
        break;
    }

    // Sort
    switch (_sortBy) {
      case 'newest':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'oldest':
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'rating_high':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'rating_low':
        filtered.sort((a, b) => a.rating.compareTo(b.rating));
        break;
    }

    return filtered;
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Bộ lọc', style: AppTextStyles.h4),
                  TextButton(
                    onPressed: () {
                      setModalState(() {
                        _filterReply = 'all';
                        _sortBy = 'newest';
                      });
                      setState(() {});
                    },
                    child: const Text('Đặt lại'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Phản hồi', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Tất cả'),
                    selected: _filterReply == 'all',
                    onSelected: (_) {
                      setModalState(() => _filterReply = 'all');
                      setState(() {});
                    },
                  ),
                  FilterChip(
                    label: const Text('Có phản hồi'),
                    selected: _filterReply == 'with_reply',
                    onSelected: (_) {
                      setModalState(() => _filterReply = 'with_reply');
                      setState(() {});
                    },
                  ),
                  FilterChip(
                    label: const Text('Chưa phản hồi'),
                    selected: _filterReply == 'no_reply',
                    onSelected: (_) {
                      setModalState(() => _filterReply = 'no_reply');
                      setState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Sắp xếp', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Mới nhất'),
                    selected: _sortBy == 'newest',
                    onSelected: (_) {
                      setModalState(() => _sortBy = 'newest');
                      setState(() {});
                    },
                  ),
                  FilterChip(
                    label: const Text('Cũ nhất'),
                    selected: _sortBy == 'oldest',
                    onSelected: (_) {
                      setModalState(() => _sortBy = 'oldest');
                      setState(() {});
                    },
                  ),
                  FilterChip(
                    label: const Text('Rating cao'),
                    selected: _sortBy == 'rating_high',
                    onSelected: (_) {
                      setModalState(() => _sortBy = 'rating_high');
                      setState(() {});
                    },
                  ),
                  FilterChip(
                    label: const Text('Rating thấp'),
                    selected: _sortBy == 'rating_low',
                    onSelected: (_) {
                      setModalState(() => _sortBy = 'rating_low');
                      setState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Áp dụng'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getSortLabel(String sort) {
    switch (sort) {
      case 'oldest':
        return 'Cũ nhất';
      case 'rating_high':
        return 'Rating cao';
      case 'rating_low':
        return 'Rating thấp';
      default:
        return '';
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.rate_review_outlined, size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text(
            'Không tìm thấy đánh giá nào',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteReview(ReviewEntity review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa đánh giá'),
        content: const Text(
          'Bạn có chắc muốn xóa đánh giá này?\n'
          'Hành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance
            .collection('reviews')
            .doc(review.id)
            .delete();

        // Update place rating count
        final placeRef = FirebaseFirestore.instance.collection('places').doc(review.placeId);
        final placeDoc = await placeRef.get();
        if (placeDoc.exists) {
          final currentCount = placeDoc.data()?['reviewCount'] ?? 0;
          if (currentCount > 0) {
            await placeRef.update({
              'reviewCount': FieldValue.increment(-1),
            });
          }
        }

        if (mounted) {
          SnackbarUtils.showSuccess(context, 'Đã xóa đánh giá');
        }
      } catch (e) {
        if (mounted) {
          SnackbarUtils.showError(context, 'Lỗi: $e');
        }
      }
    }
  }

  Future<void> _deleteOwnerReply(String reviewId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa phản hồi'),
        content: const Text('Bạn có chắc muốn xóa phản hồi của chủ quán?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance
            .collection('reviews')
            .doc(reviewId)
            .update({
          'ownerReply': FieldValue.delete(),
          'ownerReplyAt': FieldValue.delete(),
        });

        if (mounted) {
          SnackbarUtils.showSuccess(context, 'Đã xóa phản hồi');
        }
      } catch (e) {
        if (mounted) {
          SnackbarUtils.showError(context, 'Lỗi: $e');
        }
      }
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final Color? color;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: (color ?? AppColors.primary).withValues(alpha: 0.2),
      checkmarkColor: color ?? AppColors.primary,
    );
  }
}

class _ReviewAdminCard extends StatelessWidget {
  final ReviewEntity review;
  final VoidCallback onViewPlace;
  final VoidCallback onDelete;
  final VoidCallback? onDeleteReply;

  const _ReviewAdminCard({
    required this.review,
    required this.onViewPlace,
    required this.onDelete,
    this.onDeleteReply,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.surface,
                  backgroundImage: review.userAvatar != null
                      ? CachedNetworkImageProvider(review.userAvatar!)
                      : null,
                  child: review.userAvatar == null
                      ? const Icon(Icons.person, size: 20, color: AppColors.textTertiary)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.userName ?? 'Người dùng',
                        style: AppTextStyles.labelMedium,
                      ),
                      Text(
                        timeago.format(review.createdAt, locale: 'vi'),
                        style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
                // Rating
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getRatingColor(review.rating).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, size: 16, color: _getRatingColor(review.rating)),
                      const SizedBox(width: 4),
                      Text(
                        review.rating.toStringAsFixed(1),
                        style: AppTextStyles.labelSmall.copyWith(
                          color: _getRatingColor(review.rating),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                // Menu
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'view':
                        onViewPlace();
                        break;
                      case 'delete':
                        onDelete();
                        break;
                      case 'deleteReply':
                        onDeleteReply?.call();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'view',
                      child: Text('Xem quán'),
                    ),
                    if (onDeleteReply != null)
                      const PopupMenuItem(
                        value: 'deleteReply',
                        child: Text('Xóa phản hồi', style: TextStyle(color: AppColors.warning)),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Xóa đánh giá', style: TextStyle(color: AppColors.error)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Comment
            Text(
              review.comment,
              style: AppTextStyles.bodyMedium,
            ),
            // Images
            if (review.images.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: review.images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: review.images[index],
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),
            ],
            // Owner reply
            if (review.ownerReply != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.reply, size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Phản hồi từ chủ quán',
                          style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      review.ownerReply!,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
            // Place link
            const SizedBox(height: 12),
            InkWell(
              onTap: onViewPlace,
              child: Row(
                children: [
                  const Icon(Icons.store_outlined, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Xem quán',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                  ),
                  const Icon(Icons.chevron_right, size: 16, color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRatingColor(double rating) {
    if (rating >= 4) return AppColors.success;
    if (rating >= 3) return AppColors.warning;
    return AppColors.error;
  }
}
