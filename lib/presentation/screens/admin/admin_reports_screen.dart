import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/enums/report_type.dart';
import '../../../shared/utils/snackbar_utils.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_error.dart';

/// Report entity
class ReportEntity {
  final String id;
  final String placeId;
  final String placeName;
  final String? reviewId;
  final String userId;
  final String userName;
  final ReportType type;
  final String message;
  final ReportStatus status;
  final bool isRead;
  final DateTime createdAt;

  ReportEntity({
    required this.id,
    required this.placeId,
    required this.placeName,
    this.reviewId,
    required this.userId,
    required this.userName,
    required this.type,
    required this.message,
    required this.status,
    required this.isRead,
    required this.createdAt,
  });

  factory ReportEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReportEntity(
      id: doc.id,
      placeId: data['placeId'] ?? '',
      placeName: data['placeName'] ?? '',
      reviewId: data['reviewId'],
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Người dùng',
      type: ReportType.fromString(data['type']),
      message: data['message'] ?? '',
      status: ReportStatus.fromString(data['status']),
      isRead: data['isRead'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

/// All reports stream provider
final adminReportsProvider = StreamProvider<List<ReportEntity>>((ref) {
  return FirebaseFirestore.instance
      .collection('reports')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => ReportEntity.fromFirestore(doc)).toList());
});

/// Unread reports count provider
final unreadReportsCountProvider = StreamProvider<int>((ref) {
  return FirebaseFirestore.instance
      .collection('reports')
      .where('isRead', isEqualTo: false)
      .snapshots()
      .map((snapshot) => snapshot.docs.length);
});

/// Admin Reports screen with full management
class AdminReportsScreen extends ConsumerStatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  ConsumerState<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends ConsumerState<AdminReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _filterType = 'all';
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
    final reportsAsync = ref.watch(adminReportsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Báo cáo vi phạm'),
        actions: [
          // Mark all as read
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () => _markAllAsRead(),
            tooltip: 'Đánh dấu tất cả đã đọc',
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
                    hintText: 'Tìm kiếm báo cáo...',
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
              if (_filterType != 'all' || _sortBy != 'newest')
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      if (_filterType != 'all')
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Chip(
                            label: Text(ReportType.fromString(_filterType).displayName),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () => setState(() => _filterType = 'all'),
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
                    child: reportsAsync.when(
                      data: (reports) {
                        final unread = reports.where((r) => !r.isRead).length;
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Chưa đọc'),
                            if (unread > 0) ...[
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$unread',
                                  style: const TextStyle(color: Colors.white, fontSize: 10),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                      loading: () => const Text('Chưa đọc'),
                      error: (_, __) => const Text('Chưa đọc'),
                    ),
                  ),
                  Tab(
                    child: reportsAsync.when(
                      data: (reports) => Text('Đã đọc (${reports.where((r) => r.isRead).length})'),
                      loading: () => const Text('Đã đọc'),
                      error: (_, __) => const Text('Đã đọc'),
                    ),
                  ),
                  Tab(
                    child: reportsAsync.when(
                      data: (reports) => Text('Tất cả (${reports.length})'),
                      loading: () => const Text('Tất cả'),
                      error: (_, __) => const Text('Tất cả'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: reportsAsync.when(
        data: (reports) {
          // Apply all filters
          var filteredReports = _applyFilters(reports);

          final unreadReports = filteredReports.where((r) => !r.isRead).toList();
          final readReports = filteredReports.where((r) => r.isRead).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              unreadReports.isEmpty
                  ? _buildEmptyTab('Không có báo cáo chưa đọc')
                  : _buildReportsList(unreadReports),
              readReports.isEmpty
                  ? _buildEmptyTab('Không có báo cáo đã đọc')
                  : _buildReportsList(readReports),
              filteredReports.isEmpty
                  ? _buildEmptyTab('Không có báo cáo nào')
                  : _buildReportsList(filteredReports),
            ],
          );
        },
        loading: () => const AppLoading(),
        error: (error, _) => AppError(
          message: error.toString(),
          onRetry: () => ref.invalidate(adminReportsProvider),
        ),
      ),
    );
  }

  List<ReportEntity> _applyFilters(List<ReportEntity> reports) {
    var filtered = reports.toList();

    // Search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((r) =>
          r.placeName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.userName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.message.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    // Type filter
    if (_filterType != 'all') {
      filtered = filtered.where((r) => r.type.name == _filterType).toList();
    }

    // Sort
    switch (_sortBy) {
      case 'newest':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'oldest':
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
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
                        _filterType = 'all';
                        _sortBy = 'newest';
                      });
                      setState(() {});
                    },
                    child: const Text('Đặt lại'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Loại báo cáo', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Tất cả'),
                    selected: _filterType == 'all',
                    onSelected: (_) {
                      setModalState(() => _filterType = 'all');
                      setState(() {});
                    },
                  ),
                  ...ReportType.values.map((type) => FilterChip(
                        label: Text(type.displayName),
                        selected: _filterType == type.name,
                        onSelected: (_) {
                          setModalState(() => _filterType = type.name);
                          setState(() {});
                        },
                      )),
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

  Widget _buildReportsList(List<ReportEntity> reports) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];
        return _ReportCard(
          report: report,
          onMarkAsRead: () => _markAsRead(report.id, !report.isRead),
          onViewPlace: () => context.push('/place/${report.placeId}'),
          onDelete: () => _deleteReport(report),
        );
      },
    );
  }

  Future<void> _markAsRead(String reportId, bool isRead) async {
    try {
      await FirebaseFirestore.instance
          .collection('reports')
          .doc(reportId)
          .update({'isRead': isRead});
    } catch (e) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Lỗi: $e');
      }
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      final snapshot = await FirebaseFirestore.instance
          .collection('reports')
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();

      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Đã đánh dấu tất cả đã đọc');
      }
    } catch (e) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Lỗi: $e');
      }
    }
  }

  Future<void> _deleteReport(ReportEntity report) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa báo cáo'),
        content: const Text('Bạn có chắc muốn xóa báo cáo này?'),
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
            .collection('reports')
            .doc(report.id)
            .delete();

        if (mounted) {
          SnackbarUtils.showSuccess(context, 'Đã xóa báo cáo');
        }
      } catch (e) {
        if (mounted) {
          SnackbarUtils.showError(context, 'Lỗi: $e');
        }
      }
    }
  }
}

class _ReportCard extends StatelessWidget {
  final ReportEntity report;
  final VoidCallback onMarkAsRead;
  final VoidCallback onViewPlace;
  final VoidCallback onDelete;

  const _ReportCard({
    required this.report,
    required this.onMarkAsRead,
    required this.onViewPlace,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: report.isRead ? null : AppColors.primary.withValues(alpha: 0.05),
      child: InkWell(
        onTap: onViewPlace,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  // Unread indicator
                  if (!report.isRead)
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  // Type badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTypeColor(report.type).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      report.type.displayName,
                      style: AppTextStyles.caption.copyWith(
                        color: _getTypeColor(report.type),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timeago.format(report.createdAt, locale: 'vi'),
                    style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
                  ),
                  // Menu
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'read':
                          onMarkAsRead();
                          break;
                        case 'view':
                          onViewPlace();
                          break;
                        case 'delete':
                          onDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'read',
                        child: Text(report.isRead ? 'Đánh dấu chưa đọc' : 'Đánh dấu đã đọc'),
                      ),
                      const PopupMenuItem(
                        value: 'view',
                        child: Text('Xem quán'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Xóa', style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Place name with link
              InkWell(
                onTap: onViewPlace,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.store, size: 20, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          report.placeName,
                          style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                        ),
                      ),
                      const Icon(Icons.open_in_new, size: 16, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Message
              Text(
                report.message,
                style: AppTextStyles.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              // Reporter info
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 16, color: AppColors.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    'Báo cáo bởi: ${report.userName}',
                    style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(ReportType type) {
    switch (type) {
      case ReportType.wrongInfo:
        return AppColors.warning;
      case ReportType.closed:
        return AppColors.textSecondary;
      case ReportType.spam:
        return AppColors.error;
      case ReportType.inappropriate:
        return AppColors.error;
      case ReportType.other:
        return AppColors.primary;
    }
  }
}
