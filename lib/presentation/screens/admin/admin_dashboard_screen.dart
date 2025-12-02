import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../data/providers/realtime_providers.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'admin_reports_screen.dart';
import 'admin_users_screen.dart';

/// Admin Dashboard screen
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final pendingCount = ref.watch(realtimePendingCountProvider);
    final totalPlaces = ref.watch(realtimeApprovedCountProvider);
    final usersAsync = ref.watch(adminUsersProvider);
    final reportsAsync = ref.watch(unreadReportsCountProvider);

    if (user == null || !user.role.isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Không có quyền truy cập')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quản trị'),
        // Real-time - no refresh needed
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Real-time streams auto-update
          ref.invalidate(realtimePendingCountProvider);
          ref.invalidate(realtimeApprovedCountProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Pending alert
            pendingCount.when(
              data: (count) => count > 0
                  ? Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.warning,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$count',
                              style: AppTextStyles.h4.copyWith(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Quán chờ duyệt', style: AppTextStyles.labelLarge),
                                Text(
                                  'Có $count quán đang chờ bạn duyệt',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push('/admin/pending-places'),
                            child: const Text('Duyệt ngay'),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            // Stats cards
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.store,
                    label: 'Tổng quán',
                    value: totalPlaces.when(
                      data: (count) => count.toString(),
                      loading: () => '--',
                      error: (_, __) => '--',
                    ),
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.pending_actions,
                    label: 'Chờ duyệt',
                    value: pendingCount.when(
                      data: (count) => count.toString(),
                      loading: () => '--',
                      error: (_, __) => '--',
                    ),
                    color: AppColors.warning,
                    onTap: () => context.push('/admin/pending-places'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.people,
                    label: 'Người dùng',
                    value: usersAsync.when(
                      data: (users) => users.length.toString(),
                      loading: () => '--',
                      error: (_, __) => '--',
                    ),
                    color: AppColors.success,
                    onTap: () => context.push('/admin/users'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.report,
                    label: 'Báo cáo mới',
                    value: reportsAsync.when(
                      data: (count) => count.toString(),
                      loading: () => '--',
                      error: (_, __) => '--',
                    ),
                    color: AppColors.error,
                    onTap: () => context.push('/admin/reports'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Menu
            Text('Quản lý', style: AppTextStyles.h4),
            const SizedBox(height: 12),
            _AdminMenuItem(
              icon: Icons.pending_actions,
              title: 'Duyệt quán mới',
              subtitle: 'Các quán đang chờ duyệt',
              badge: pendingCount.when(
                data: (count) => count > 0 ? count : null,
                loading: () => null,
                error: (_, __) => null,
              ),
              onTap: () => context.push('/admin/pending-places'),
            ),
            _AdminMenuItem(
              icon: Icons.store_mall_directory,
              title: 'Quản lý quán',
              subtitle: 'Xem, chỉnh sửa, xóa quán',
              onTap: () => context.push('/admin/places'),
            ),
            _AdminMenuItem(
              icon: Icons.people_outline,
              title: 'Quản lý người dùng',
              subtitle: 'Xem, phân quyền người dùng',
              onTap: () => context.push('/admin/users'),
            ),
            _AdminMenuItem(
              icon: Icons.rate_review_outlined,
              title: 'Quản lý đánh giá',
              subtitle: 'Xem, xóa đánh giá và phản hồi',
              onTap: () => context.push('/admin/reviews'),
            ),
            _AdminMenuItem(
              icon: Icons.report_outlined,
              title: 'Báo cáo vi phạm',
              subtitle: 'Xử lý các báo cáo vi phạm',
              badge: reportsAsync.when(
                data: (count) => count > 0 ? count : null,
                loading: () => null,
                error: (_, __) => null,
              ),
              onTap: () => context.push('/admin/reports'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: AppTextStyles.h2.copyWith(color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int? badge;

  const _AdminMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: AppTextStyles.labelLarge),
        subtitle: Text(subtitle, style: AppTextStyles.caption),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge.toString(),
                  style: AppTextStyles.labelSmall.copyWith(color: Colors.white),
                ),
              ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
