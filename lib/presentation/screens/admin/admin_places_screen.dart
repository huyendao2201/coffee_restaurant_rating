import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/utils/snackbar_utils.dart';
import '../../../shared/enums/place_category.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/realtime_providers.dart';
import '../../../domain/entities/place_entity.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_error.dart';

/// All places provider for admin (includes both approved and pending)
final adminAllPlacesProvider = StreamProvider<List<PlaceEntity>>((ref) {
  final service = ref.watch(realtimeServiceProvider);
  return service.watchAllPlaces();
});

/// Admin Places screen with full CRUD
class AdminPlacesScreen extends ConsumerStatefulWidget {
  final bool pendingOnly;

  const AdminPlacesScreen({super.key, this.pendingOnly = false});

  @override
  ConsumerState<AdminPlacesScreen> createState() => _AdminPlacesScreenState();
}

class _AdminPlacesScreenState extends ConsumerState<AdminPlacesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _categoryFilter = 'all';
  String _ratingFilter = 'all';
  String _sortBy = 'newest';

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
    final placesAsync = ref.watch(adminAllPlacesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quản lý quán'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/add-place'),
            tooltip: 'Thêm quán mới',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm quán...',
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
              if (_categoryFilter != 'all' || _ratingFilter != 'all' || _sortBy != 'newest')
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      if (_categoryFilter != 'all')
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Chip(
                            label: Text(PlaceCategory.fromString(_categoryFilter).displayName),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () => setState(() => _categoryFilter = 'all'),
                          ),
                        ),
                      if (_ratingFilter != 'all')
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Chip(
                            label: Text(_getRatingFilterLabel(_ratingFilter)),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () => setState(() => _ratingFilter = 'all'),
                          ),
                        ),
                      if (_sortBy != 'newest')
                        Chip(
                          label: Text(_getSortLabel(_sortBy)),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () => setState(() => _sortBy = 'newest'),
                        ),
                    ],
                  ),
                ),
              // Tabs
              TabBar(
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
            ],
          ),
        ),
      ),
      body: placesAsync.when(
        data: (places) {
          // Apply all filters
          var filteredPlaces = _applyFilters(places);

          final approvedPlaces = filteredPlaces.where((p) => p.isApproved).toList();
          final pendingPlaces = filteredPlaces.where((p) => !p.isApproved).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildPlacesList(filteredPlaces),
              approvedPlaces.isEmpty
                  ? _buildEmptyTab('Không có quán nào đã duyệt')
                  : _buildPlacesList(approvedPlaces),
              pendingPlaces.isEmpty
                  ? _buildEmptyTab('Không có quán nào chờ duyệt')
                  : _buildPlacesList(pendingPlaces),
            ],
          );
        },
        loading: () => const AppLoading(),
        error: (error, _) => AppError(
          message: error.toString(),
          onRetry: () => ref.invalidate(adminAllPlacesProvider),
        ),
      ),
    );
  }

  List<PlaceEntity> _applyFilters(List<PlaceEntity> places) {
    var filtered = places.toList();

    // Search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) =>
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.address.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    // Category filter
    if (_categoryFilter != 'all') {
      filtered = filtered.where((p) => p.category.name == _categoryFilter).toList();
    }

    // Rating filter
    switch (_ratingFilter) {
      case 'high':
        filtered = filtered.where((p) => p.avgRating >= 4).toList();
        break;
      case 'medium':
        filtered = filtered.where((p) => p.avgRating >= 3 && p.avgRating < 4).toList();
        break;
      case 'low':
        filtered = filtered.where((p) => p.avgRating < 3).toList();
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
        filtered.sort((a, b) => b.avgRating.compareTo(a.avgRating));
        break;
      case 'rating_low':
        filtered.sort((a, b) => a.avgRating.compareTo(b.avgRating));
        break;
      case 'name_az':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'name_za':
        filtered.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'reviews':
        filtered.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
    }

    return filtered;
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              controller: scrollController,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Bộ lọc', style: AppTextStyles.h4),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          _categoryFilter = 'all';
                          _ratingFilter = 'all';
                          _sortBy = 'newest';
                        });
                        setState(() {});
                      },
                      child: const Text('Đặt lại'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Category filter
                Text('Danh mục', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Tất cả'),
                      selected: _categoryFilter == 'all',
                      onSelected: (_) {
                        setModalState(() => _categoryFilter = 'all');
                        setState(() {});
                      },
                    ),
                    ...PlaceCategory.values.map((cat) => FilterChip(
                          label: Text(cat.displayName),
                          selected: _categoryFilter == cat.name,
                          onSelected: (_) {
                            setModalState(() => _categoryFilter = cat.name);
                            setState(() {});
                          },
                        )),
                  ],
                ),
                const SizedBox(height: 16),
                // Rating filter
                Text('Đánh giá', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Tất cả'),
                      selected: _ratingFilter == 'all',
                      onSelected: (_) {
                        setModalState(() => _ratingFilter = 'all');
                        setState(() {});
                      },
                    ),
                    FilterChip(
                      label: const Text('⭐ 4+ (Cao)'),
                      selected: _ratingFilter == 'high',
                      onSelected: (_) {
                        setModalState(() => _ratingFilter = 'high');
                        setState(() {});
                      },
                    ),
                    FilterChip(
                      label: const Text('⭐ 3-4 (TB)'),
                      selected: _ratingFilter == 'medium',
                      onSelected: (_) {
                        setModalState(() => _ratingFilter = 'medium');
                        setState(() {});
                      },
                    ),
                    FilterChip(
                      label: const Text('⭐ <3 (Thấp)'),
                      selected: _ratingFilter == 'low',
                      onSelected: (_) {
                        setModalState(() => _ratingFilter = 'low');
                        setState(() {});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Sort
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
                    FilterChip(
                      label: const Text('Tên A-Z'),
                      selected: _sortBy == 'name_az',
                      onSelected: (_) {
                        setModalState(() => _sortBy = 'name_az');
                        setState(() {});
                      },
                    ),
                    FilterChip(
                      label: const Text('Tên Z-A'),
                      selected: _sortBy == 'name_za',
                      onSelected: (_) {
                        setModalState(() => _sortBy = 'name_za');
                        setState(() {});
                      },
                    ),
                    FilterChip(
                      label: const Text('Nhiều đánh giá'),
                      selected: _sortBy == 'reviews',
                      onSelected: (_) {
                        setModalState(() => _sortBy = 'reviews');
                        setState(() {});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Áp dụng'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getRatingFilterLabel(String filter) {
    switch (filter) {
      case 'high':
        return '⭐ 4+ (Cao)';
      case 'medium':
        return '⭐ 3-4 (TB)';
      case 'low':
        return '⭐ <3 (Thấp)';
      default:
        return '';
    }
  }

  String _getSortLabel(String sort) {
    switch (sort) {
      case 'oldest':
        return 'Cũ nhất';
      case 'rating_high':
        return 'Rating cao';
      case 'rating_low':
        return 'Rating thấp';
      case 'name_az':
        return 'Tên A-Z';
      case 'name_za':
        return 'Tên Z-A';
      case 'reviews':
        return 'Nhiều đánh giá';
      default:
        return '';
    }
  }

  Widget _buildEmptyTab(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text(message, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildPlacesList(List<PlaceEntity> places) {
    if (places.isEmpty) {
      return _buildEmptyTab('Không tìm thấy quán nào');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: places.length,
      itemBuilder: (context, index) {
        final place = places[index];
        return _PlaceAdminCard(
          place: place,
          onApprove: !place.isApproved ? () => _approvePlace(place.id) : null,
          onUnapprove: place.isApproved ? () => _unapprovePlace(place.id) : null,
          onEdit: () => context.push('/edit-place/${place.id}'),
          onDelete: () => _deletePlace(place),
          onView: () => context.push('/place/${place.id}'),
        );
      },
    );
  }

  Future<void> _approvePlace(String placeId) async {
    final placeRepo = ref.read(placeRepositoryProvider);
    final result = await placeRepo.approvePlace(placeId);

    result.fold(
      (error) => SnackbarUtils.showError(context, error.message),
      (_) => SnackbarUtils.showSuccess(context, 'Đã duyệt quán'),
    );
  }

  Future<void> _unapprovePlace(String placeId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy duyệt quán'),
        content: const Text('Quán sẽ không còn hiển thị công khai. Bạn có chắc?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.warning),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final placeRepo = ref.read(placeRepositoryProvider);
      final result = await placeRepo.unapprovePlace(placeId);

      result.fold(
        (error) => SnackbarUtils.showError(context, error.message),
        (_) => SnackbarUtils.showSuccess(context, 'Đã hủy duyệt quán'),
      );
    }
  }

  Future<void> _deletePlace(PlaceEntity place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa quán'),
        content: Text('Bạn có chắc muốn xóa "${place.name}"?\nHành động này không thể hoàn tác.'),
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
      final placeRepo = ref.read(placeRepositoryProvider);
      final result = await placeRepo.deletePlace(place.id);

      result.fold(
        (error) => SnackbarUtils.showError(context, error.message),
        (_) => SnackbarUtils.showSuccess(context, 'Đã xóa quán'),
      );
    }
  }
}

class _PlaceAdminCard extends StatelessWidget {
  final PlaceEntity place;
  final VoidCallback? onApprove;
  final VoidCallback? onUnapprove;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onView;

  const _PlaceAdminCard({
    required this.place,
    this.onApprove,
    this.onUnapprove,
    required this.onEdit,
    required this.onDelete,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onView,
        child: Column(
          children: [
            Row(
              children: [
                // Image
                SizedBox(
                  width: 80,
                  height: 80,
                  child: place.images.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: place.images.first,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: AppColors.surface,
                            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: AppColors.surface,
                            child: const Icon(Icons.store, color: AppColors.textTertiary),
                          ),
                        )
                      : Container(
                          color: AppColors.surface,
                          child: const Icon(Icons.store, size: 32, color: AppColors.textTertiary),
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
                          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: AppColors.warning),
                            const SizedBox(width: 4),
                            Text(place.avgRating.toStringAsFixed(1), style: AppTextStyles.caption),
                            const SizedBox(width: 8),
                            Text('${place.reviewCount} đánh giá',
                                style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Menu
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'view':
                        onView();
                        break;
                      case 'edit':
                        onEdit();
                        break;
                      case 'approve':
                        onApprove?.call();
                        break;
                      case 'unapprove':
                        onUnapprove?.call();
                        break;
                      case 'delete':
                        onDelete();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'view', child: Text('Xem chi tiết')),
                    const PopupMenuItem(value: 'edit', child: Text('Chỉnh sửa')),
                    if (onApprove != null)
                      const PopupMenuItem(
                        value: 'approve',
                        child: Text('Duyệt', style: TextStyle(color: AppColors.success)),
                      ),
                    if (onUnapprove != null)
                      const PopupMenuItem(
                        value: 'unapprove',
                        child: Text('Hủy duyệt', style: TextStyle(color: AppColors.warning)),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Xóa', style: TextStyle(color: AppColors.error)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
