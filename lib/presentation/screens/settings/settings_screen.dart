import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/notification_viewmodel.dart';

/// Settings screen
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cài đặt'),
      ),
      body: ListView(
        children: [
          _buildSection(
            title: 'Tài khoản',
            children: [
              _SettingsItem(
                icon: Icons.person_outline,
                title: 'Chỉnh sửa hồ sơ',
                onTap: () => context.push('/edit-profile'),
              ),
              _SettingsItem(
                icon: Icons.lock_outline,
                title: 'Đổi mật khẩu',
                onTap: () {
                  // TODO: Change password
                },
              ),
            ],
          ),
          _buildSection(
            title: 'Thông báo',
            children: [
              _NotificationToggle(),
            ],
          ),
          _buildSection(
            title: 'Ứng dụng',
            children: [
              _SettingsItem(
                icon: Icons.language,
                title: 'Ngôn ngữ',
                subtitle: 'Tiếng Việt',
                onTap: () {
                  // TODO: Language settings
                },
              ),
              _SettingsItem(
                icon: Icons.dark_mode_outlined,
                title: 'Giao diện',
                subtitle: 'Sáng',
                onTap: () {
                  // TODO: Theme settings
                },
              ),
            ],
          ),
          _buildSection(
            title: 'Khác',
            children: [
              _SettingsItem(
                icon: Icons.info_outline,
                title: 'Về ứng dụng',
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'Coffee & Restaurant Rating',
                    applicationVersion: '1.0.0',
                    applicationLegalese: '© 2024',
                  );
                },
              ),
              _SettingsItem(
                icon: Icons.privacy_tip_outlined,
                title: 'Chính sách bảo mật',
                onTap: () {
                  // TODO: Privacy policy
                },
              ),
              _SettingsItem(
                icon: Icons.description_outlined,
                title: 'Điều khoản sử dụng',
                onTap: () {
                  // TODO: Terms of service
                },
              ),
              _SettingsItem(
                icon: Icons.bug_report_outlined,
                title: 'Developer Tools',
                onTap: () => context.push('/dev-tools'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Đăng xuất'),
                    content: const Text('Bạn có chắc muốn đăng xuất?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Đăng xuất'),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  await ref.read(authViewModelProvider.notifier).signOut();
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              child: const Text('Đăng xuất'),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _SettingsItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary),
      onTap: onTap,
    );
  }
}

class _NotificationToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationState = ref.watch(notificationViewModelProvider);

    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_outlined, color: AppColors.textSecondary),
          title: const Text('Nhận thông báo'),
          subtitle: const Text('Thông báo khi có đánh giá mới'),
          value: notificationState.isEnabled,
          onChanged: (value) {
            ref.read(notificationViewModelProvider.notifier).toggleNotifications(value);
          },
        ),
        if (notificationState.subscribedPlaces.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.store_outlined, color: AppColors.textSecondary),
            title: const Text('Quán đang theo dõi'),
            subtitle: Text('${notificationState.subscribedPlaces.length} quán'),
          ),
      ],
    );
  }
}
