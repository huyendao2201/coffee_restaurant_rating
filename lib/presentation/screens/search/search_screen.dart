import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/enums/place_category.dart';
import '../../../domain/entities/place_entity.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/local_providers.dart';
import '../../../data/local/models/search_history_model.dart';
import '../../../data/local/models/recently_viewed_model.dart';
import '../../viewmodels/favorite_viewmodel.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_error.dart';
import '../../widgets/place/place_card.dart';

/// Search ViewModel
final searchQueryProvider = StateProvider<String>((ref) => '');
final searchCategoryProvider = StateProvider<PlaceCategory?>((ref) => null);
final isSearchingProvider = StateProvider<bool>((ref) => false);

final searchResultsProvider = FutureProvider<List<PlaceEntity>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final category = ref.watch(searchCategoryProvider);
  
  if (query.trim().isEmpty && category == null) {
    return [];
  }
  
  final placeRepo = ref.watch(placeRepositoryProvider);
  final result = await placeRepo.searchPlaces(
    query.trim(),
    category: category,
    limit: 50,
  );
  
  return result.fold(
    (error) => [],
    (places) => places,
  );
});

/// Search screen
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  final _debouncer = Debouncer(milliseconds: 300);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() {}); // Rebuild to show/hide action buttons
    ref.read(isSearchingProvider.notifier).state = query.trim().isNotEmpty;
    _debouncer.run(() {
      ref.read(searchQueryProvider.notifier).state = query;
    });
  }

  void _onSubmitSearch(String query) {
    if (query.trim().isNotEmpty) {
      // Save to search history
      ref.read(searchHistoryNotifierProvider.notifier).addSearch(query.trim());
      ref.read(searchQueryProvider.notifier).state = query;
    }
  }

  void _onHistoryTap(String query) {
    _searchController.text = query;
    _onSubmitSearch(query);
  }

  void _onCategorySelected(PlaceCategory? category) {
    ref.read(searchCategoryProvider.notifier).state = category;
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = ref.watch(searchCategoryProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final favoritesState = ref.watch(favoritesViewModelProvider);
    final isSearching = ref.watch(isSearchingProvider);
    final searchHistory = ref.watch(searchHistoryNotifierProvider);
    final recentlyViewed = ref.watch(recentlyViewedNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: 'Tìm kiếm quán...',
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          style: AppTextStyles.bodyLarge,
          onChanged: _onSearch,
          onSubmitted: _onSubmitSearch,
          textInputAction: TextInputAction.search,
        ),
        actions: [
          if (_searchController.text.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                _onSubmitSearch(_searchController.text);
                FocusScope.of(context).unfocus();
              },
            ),
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                setState(() {});
                ref.read(isSearchingProvider.notifier).state = false;
                ref.read(searchQueryProvider.notifier).state = '';
              },
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // Category filter
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _FilterChip(
                  label: 'Tất cả',
                  isSelected: selectedCategory == null,
                  onTap: () => _onCategorySelected(null),
                ),
                ...PlaceCategory.values.map((category) {
                  return _FilterChip(
                    label: category.displayName,
                    isSelected: selectedCategory == category,
                    onTap: () => _onCategorySelected(category),
                  );
                }),
              ],
            ),
          ),
          const Divider(height: 1),
          // Content
          Expanded(
            child: !isSearching
                ? _buildHistoryAndRecent(searchHistory, recentlyViewed)
                : _buildSearchResults(searchResults, favoritesState),
          ),
        ],
      ),
    );
  }

  /// Build search history and recently viewed section
  Widget _buildHistoryAndRecent(
    AsyncValue<List<SearchHistoryModel>> searchHistory,
    AsyncValue<List<RecentlyViewedModel>> recentlyViewed,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Search History Section
        searchHistory.when(
          data: (history) {
            if (history.isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Lịch sử tìm kiếm', style: AppTextStyles.labelLarge),
                    TextButton(
                      onPressed: () {
                        _showClearHistoryDialog();
                      },
                      child: Text(
                        'Xóa tất cả',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: history.take(10).map((item) {
                    return _HistoryChip(
                      query: item.query,
                      onTap: () => _onHistoryTap(item.query),
                      onDelete: () {
                        ref
                            .read(searchHistoryNotifierProvider.notifier)
                            .deleteSearch(item.id);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
              ],
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Lỗi: $e', style: TextStyle(color: AppColors.error)),
          ),
        ),

        // Recently Viewed Section
        recentlyViewed.when(
          data: (recent) {
            if (recent.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Đã xem gần đây', style: AppTextStyles.labelLarge),
                    TextButton(
                      onPressed: () {
                        _showClearRecentDialog();
                      },
                      child: Text(
                        'Xóa tất cả',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...recent.take(5).map((item) {
                  return _RecentViewedItem(
                    item: item,
                    onTap: () => context.push('/place/${item.placeId}'),
                    onDelete: () {
                      ref
                          .read(recentlyViewedNotifierProvider.notifier)
                          .deletePlace(item.placeId);
                    },
                  );
                }),
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),

        // Empty state - show when both are loaded and empty
        Builder(
          builder: (context) {
            final historyEmpty = searchHistory.valueOrNull?.isEmpty ?? true;
            final recentEmpty = recentlyViewed.valueOrNull?.isEmpty ?? true;
            final isLoading = searchHistory.isLoading || recentlyViewed.isLoading;
            
            if (isLoading || !historyEmpty || !recentEmpty) {
              return const SizedBox.shrink();
            }
            
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),
                  Icon(
                    Icons.search,
                    size: 64,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nhập từ khóa để tìm kiếm quán',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// Build search results
  Widget _buildSearchResults(
    AsyncValue<List<PlaceEntity>> searchResults,
    FavoritesState favoritesState,
  ) {
    return searchResults.when(
      data: (places) {
        if (places.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Không tìm thấy kết quả',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: places.length,
          itemBuilder: (context, index) {
            final place = places[index];
            final isFavorite = favoritesState.favoriteIds.contains(place.id);

            return PlaceCard(
              place: place,
              isFavorite: isFavorite,
              onTap: () {
                // Save to search history when selecting a result
                if (_searchController.text.trim().isNotEmpty) {
                  ref
                      .read(searchHistoryNotifierProvider.notifier)
                      .addSearch(_searchController.text.trim());
                }
                context.push('/place/${place.id}');
              },
              onFavorite: () {
                ref
                    .read(favoritesViewModelProvider.notifier)
                    .toggleFavorite(place.id);
              },
            );
          },
        );
      },
      loading: () => const AppLoading(),
      error: (error, _) => AppError(
        message: error.toString(),
        onRetry: () => ref.invalidate(searchResultsProvider),
      ),
    );
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa lịch sử tìm kiếm'),
        content: const Text('Bạn có chắc muốn xóa toàn bộ lịch sử tìm kiếm?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              ref.read(searchHistoryNotifierProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            child: Text(
              'Xóa',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearRecentDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa quán đã xem'),
        content: const Text('Bạn có chắc muốn xóa toàn bộ quán đã xem gần đây?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              ref.read(recentlyViewedNotifierProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            child: Text(
              'Xóa',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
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

/// History chip widget
class _HistoryChip extends StatelessWidget {
  final String query;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryChip({
    required this.query,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history,
              size: 16,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 6),
            Text(
              query,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onDelete,
              child: Icon(
                Icons.close,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Recently viewed item widget
class _RecentViewedItem extends StatelessWidget {
  final RecentlyViewedModel item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _RecentViewedItem({
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.placeId),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: AppColors.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: EdgeInsets.zero,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: item.placeImage != null
              ? Image.network(
                  item.placeImage!,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 56,
                    height: 56,
                    color: AppColors.surface,
                    child: const Icon(Icons.store, color: AppColors.textTertiary),
                  ),
                )
              : Container(
                  width: 56,
                  height: 56,
                  color: AppColors.surface,
                  child: const Icon(Icons.store, color: AppColors.textTertiary),
                ),
        ),
        title: Text(
          item.placeName,
          style: AppTextStyles.bodyMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            if (item.avgRating > 0) ...[
              Icon(Icons.star, size: 14, color: AppColors.warning),
              const SizedBox(width: 4),
              Text(
                item.avgRating.toStringAsFixed(1),
                style: AppTextStyles.caption,
              ),
              const SizedBox(width: 8),
            ],
            if (item.placeAddress != null)
              Expanded(
                child: Text(
                  item.placeAddress!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.close, size: 20, color: AppColors.textTertiary),
          onPressed: onDelete,
        ),
      ),
    );
  }
}

/// Debouncer utility class
class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}

