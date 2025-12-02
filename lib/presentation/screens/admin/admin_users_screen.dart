import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/enums/user_role.dart';
import '../../../shared/utils/snackbar_utils.dart';
import '../../../domain/entities/user_entity.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_error.dart';

/// All users stream provider
final adminUsersProvider = StreamProvider<List<UserEntity>>((ref) {
  return FirebaseFirestore.instance
      .collection('users')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return UserEntity(
              id: doc.id,
              email: data['email'] ?? '',
              name: data['name'] ?? '',
              avatar: data['avatar'],
              role: UserRole.fromString(data['role'] ?? 'user'),
              createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            );
          }).toList());
});

/// Admin Users screen with full CRUD
class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _sortBy = 'newest';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(adminUsersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quản lý người dùng'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm người dùng...',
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
              if (_sortBy != 'newest')
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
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
                isScrollable: true,
                tabs: [
                  Tab(
                    child: usersAsync.when(
                      data: (users) => Text('Tất cả (${users.length})'),
                      loading: () => const Text('Tất cả'),
                      error: (_, __) => const Text('Tất cả'),
                    ),
                  ),
                  Tab(
                    child: usersAsync.when(
                      data: (users) {
                        final count = users.where((u) => u.role == UserRole.user).length;
                        return Text('User ($count)');
                      },
                      loading: () => const Text('User'),
                      error: (_, __) => const Text('User'),
                    ),
                  ),
                  Tab(
                    child: usersAsync.when(
                      data: (users) {
                        final count = users.where((u) => u.role == UserRole.owner).length;
                        return Text('Owner ($count)');
                      },
                      loading: () => const Text('Owner'),
                      error: (_, __) => const Text('Owner'),
                    ),
                  ),
                  Tab(
                    child: usersAsync.when(
                      data: (users) {
                        final count = users.where((u) => u.role == UserRole.admin).length;
                        return Text('Admin ($count)');
                      },
                      loading: () => const Text('Admin'),
                      error: (_, __) => const Text('Admin'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: usersAsync.when(
        data: (users) {
          // Apply filters
          var filteredUsers = _applyFilters(users);

          final regularUsers = filteredUsers.where((u) => u.role == UserRole.user).toList();
          final owners = filteredUsers.where((u) => u.role == UserRole.owner).toList();
          final admins = filteredUsers.where((u) => u.role == UserRole.admin).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildUsersList(filteredUsers),
              regularUsers.isEmpty
                  ? _buildEmptyTab('Không có user nào')
                  : _buildUsersList(regularUsers),
              owners.isEmpty
                  ? _buildEmptyTab('Không có owner nào')
                  : _buildUsersList(owners),
              admins.isEmpty
                  ? _buildEmptyTab('Không có admin nào')
                  : _buildUsersList(admins),
            ],
          );
        },
        loading: () => const AppLoading(),
        error: (error, _) => AppError(
          message: error.toString(),
          onRetry: () => ref.invalidate(adminUsersProvider),
        ),
      ),
    );
  }

  List<UserEntity> _applyFilters(List<UserEntity> users) {
    var filtered = users.toList();

    // Search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((u) =>
          (u.name?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          (u.email?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)).toList();
    }

    // Sort
    switch (_sortBy) {
      case 'newest':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'oldest':
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'name_az':
        filtered.sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
        break;
      case 'name_za':
        filtered.sort((a, b) => (b.name ?? '').compareTo(a.name ?? ''));
        break;
      case 'email_az':
        filtered.sort((a, b) => (a.email ?? '').compareTo(b.email ?? ''));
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
                  Text('Sắp xếp', style: AppTextStyles.h4),
                  TextButton(
                    onPressed: () {
                      setModalState(() => _sortBy = 'newest');
                      setState(() {});
                    },
                    child: const Text('Đặt lại'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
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
                    label: const Text('Email A-Z'),
                    selected: _sortBy == 'email_az',
                    onSelected: (_) {
                      setModalState(() => _sortBy = 'email_az');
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
      case 'name_az':
        return 'Tên A-Z';
      case 'name_za':
        return 'Tên Z-A';
      case 'email_az':
        return 'Email A-Z';
      default:
        return '';
    }
  }

  Widget _buildEmptyTab(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline, size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text(message, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildUsersList(List<UserEntity> users) {
    if (users.isEmpty) {
      return _buildEmptyTab('Không tìm thấy người dùng nào');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return _UserAdminCard(
          user: user,
          onChangeRole: () => _showChangeRoleDialog(user),
          onDelete: () => _deleteUser(user),
        );
      },
    );
  }

  Future<void> _showChangeRoleDialog(UserEntity user) async {
    final selectedRole = await showDialog<UserRole>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thay đổi vai trò'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Người dùng: ${user.name ?? user.email}'),
            const SizedBox(height: 16),
            ...UserRole.values.map((role) => RadioListTile<UserRole>(
                  title: Text(role.displayName),
                  subtitle: Text(_getRoleDescription(role)),
                  value: role,
                  groupValue: user.role,
                  onChanged: (value) => Navigator.pop(context, value),
                )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );

    if (selectedRole != null && selectedRole != user.role) {
      await _updateUserRole(user.id, selectedRole);
    }
  }

  String _getRoleDescription(UserRole role) {
    switch (role) {
      case UserRole.user:
        return 'Xem và đánh giá quán';
      case UserRole.owner:
        return 'Quản lý quán của mình';
      case UserRole.admin:
        return 'Toàn quyền quản trị';
    }
  }

  Future<void> _updateUserRole(String userId, UserRole newRole) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({'role': newRole.name});
      
      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Đã cập nhật vai trò');
      }
    } catch (e) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Lỗi: $e');
      }
    }
  }

  Future<void> _deleteUser(UserEntity user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa người dùng'),
        content: Text(
          'Bạn có chắc muốn xóa "${user.name ?? user.email}"?\n'
          'Hành động này không thể hoàn tác và sẽ xóa tất cả dữ liệu liên quan.',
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
            .collection('users')
            .doc(user.id)
            .delete();
        
        if (mounted) {
          SnackbarUtils.showSuccess(context, 'Đã xóa người dùng');
        }
      } catch (e) {
        if (mounted) {
          SnackbarUtils.showError(context, 'Lỗi: $e');
        }
      }
    }
  }
}

class _UserAdminCard extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onChangeRole;
  final VoidCallback onDelete;

  const _UserAdminCard({
    required this.user,
    required this.onChangeRole,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.surface,
          backgroundImage: user.avatar != null
              ? CachedNetworkImageProvider(user.avatar!)
              : null,
          child: user.avatar == null
              ? const Icon(Icons.person, color: AppColors.textTertiary)
              : null,
        ),
        title: Text(
          user.name ?? 'Chưa đặt tên',
          style: AppTextStyles.labelLarge,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.email ?? '',
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _getRoleColor(user.role).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                user.role.displayName,
                style: AppTextStyles.caption.copyWith(
                  color: _getRoleColor(user.role),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'role':
                onChangeRole();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'role',
              child: Text('Thay đổi vai trò'),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Xóa', style: TextStyle(color: AppColors.error)),
            ),
          ],
        ),
        isThreeLine: true,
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
