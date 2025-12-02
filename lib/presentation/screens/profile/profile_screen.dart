import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/enums/user_role.dart';
import '../../../data/providers/realtime_providers.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/common/app_button.dart';

/// Profile screen
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final authState = ref.watch(authViewModelProvider);

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Tài khoản')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_outline, size: 80, color: AppColors.textTertiary),
              const SizedBox(height: 16),
              Text('Chưa đăng nhập', style: AppTextStyles.h4),
              const SizedBox(height: 24),
              AppButton(
                text: 'Đăng nhập',
                onPressed: () => context.go('/login'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Tài khoản')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar & Info
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.surface,
              backgroundImage: user.avatar != null
                  ? CachedNetworkImageProvider(user.avatar!)
                  : null,
              child: user.avatar == null
                  ? const Icon(Icons.person, size: 50, color: AppColors.textTertiary)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(user.name ?? 'Người dùng', style: AppTextStyles.h3),
            const SizedBox(height: 4),
            Text(
              user.email ?? '',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _getRoleColor(user.role).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                user.role.displayName,
                style: AppTextStyles.labelSmall.copyWith(color: _getRoleColor(user.role)),
              ),
            ),
            const SizedBox(height: 32),
            // Menu items
            _MenuItem(
              icon: Icons.person_outline,
              title: 'Chỉnh sửa hồ sơ',
              onTap: () => context.push('/profile/edit'),
            ),
            _MenuItem(
              icon: Icons.favorite_outline,
              title: 'Quán yêu thích',
              onTap: () => context.push('/favorites'),
            ),
            _MenuItem(
              icon: Icons.rate_review_outlined,
              title: 'Đánh giá của tôi',
              onTap: () => context.push('/my-reviews'),
            ),
            // Quán của tôi - hiển thị với badge số lượng
            _MyPlacesMenuItem(userId: user.id),
            _MenuItem(
              icon: Icons.notifications_outlined,
              title: 'Thông báo',
              onTap: () => context.push('/notifications'),
            ),
            _MenuItem(
              icon: Icons.settings_outlined,
              title: 'Cài đặt',
              onTap: () => context.push('/settings'),
            ),
            if (user.role.isAdmin)
              _MenuItem(
                icon: Icons.admin_panel_settings_outlined,
                title: 'Quản trị',
                onTap: () => context.push('/admin'),
              ),
            const SizedBox(height: 24),
            // Logout button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: authState.isLoading
                    ? null
                    : () async {
                        await ref.read(authViewModelProvider.notifier).signOut();
                        if (context.mounted) {
                          context.go('/login');
                        }
                      },
                icon: const Icon(Icons.logout, color: AppColors.error),
                label: const Text('Đăng xuất', style: TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return AppColors.error;
      case UserRole.owner:
        return AppColors.warning;
      case UserRole.user:
        return AppColors.primary;
    }
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: AppColors.textSecondary),
        title: Text(title, style: AppTextStyles.bodyMedium),
        subtitle: subtitle != null
            ? Text(subtitle!, style: AppTextStyles.caption)
            : null,
        trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary),
        onTap: onTap,
      ),
    );
  }
}

/// My Places menu item with real-time count badge
class _MyPlacesMenuItem extends ConsumerWidget {
  final String userId;

  const _MyPlacesMenuItem({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placesAsync = ref.watch(realtimeOwnerPlacesProvider(userId));

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.store_outlined, color: AppColors.textSecondary),
        title: Text('Quán của tôi', style: AppTextStyles.bodyMedium),
        subtitle: placesAsync.when(
          data: (places) {
            final pending = places.where((p) => !p.isApproved).length;
            final approved = places.where((p) => p.isApproved).length;
            if (places.isEmpty) {
              return Text(
                'Chưa có quán nào',
                style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
              );
            }
            return Row(
              children: [
                if (approved > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '$approved đã duyệt',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.success,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                if (pending > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '$pending chờ duyệt',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.warning,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            );
          },
          loading: () => Text(
            'Đang tải...',
            style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
          ),
          error: (_, __) => Text(
            'Lỗi tải dữ liệu',
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),
        ),
        trailing: placesAsync.when(
          data: (places) => places.isNotEmpty
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${places.length}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, color: AppColors.textTertiary),
                  ],
                )
              : const Icon(Icons.chevron_right, color: AppColors.textTertiary),
          loading: () => const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (_, __) => const Icon(Icons.chevron_right, color: AppColors.textTertiary),
        ),
        onTap: () => context.push('/my-places'),
      ),
    );
  }
}
