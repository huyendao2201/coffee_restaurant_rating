import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/utils/snackbar_utils.dart';
import '../../../data/providers/repository_providers.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

/// Edit Profile screen
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  File? _newAvatar;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    if (user != null) {
      _nameController.text = user.name ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _newAvatar = File(image.path);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        SnackbarUtils.showError(context, 'Vui lòng đăng nhập');
        return;
      }

      String? avatarUrl = user.avatar;

      // Upload new avatar if selected
      if (_newAvatar != null) {
        final storageRepo = ref.read(storageRepositoryProvider);
        final result = await storageRepo.uploadImage(
          file: _newAvatar!,
          path: 'avatars/${user.id}',
        );
        result.fold(
          (error) => throw Exception(error.message),
          (url) => avatarUrl = url,
        );
      }

      // Update user profile via auth viewmodel
      final success = await ref.read(authViewModelProvider.notifier).updateProfile(
        name: _nameController.text.trim(),
        avatar: avatarUrl,
      );

      if (success && mounted) {
        SnackbarUtils.showSuccess(context, 'Cập nhật thành công');
        context.pop();
      }
    } catch (e) {
      SnackbarUtils.showError(context, 'Có lỗi xảy ra: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Vui lòng đăng nhập')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chỉnh sửa hồ sơ'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Lưu'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Avatar
            Center(
              child: Stack(
                children: [
                  GestureDetector(
                    onTap: _pickAvatar,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: AppColors.surface,
                      backgroundImage: _newAvatar != null
                          ? FileImage(_newAvatar!)
                          : (user.avatar != null
                              ? CachedNetworkImageProvider(user.avatar!)
                              : null),
                      child: _newAvatar == null && user.avatar == null
                          ? const Icon(
                              Icons.person,
                              size: 60,
                              color: AppColors.textTertiary,
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickAvatar,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _pickAvatar,
                child: const Text('Thay đổi ảnh đại diện'),
              ),
            ),
            const SizedBox(height: 24),
            // Name
            AppTextField(
              controller: _nameController,
              labelText: 'Họ và tên',
              hintText: 'Nhập họ và tên',
              prefixIcon: const Icon(Icons.person_outline),
              validator: Validators.name,
            ),
            const SizedBox(height: 16),
            // Email (read-only)
            AppTextField(
              initialValue: user.email,
              labelText: 'Email',
              prefixIcon: const Icon(Icons.email_outlined),
              enabled: false,
            ),
            const SizedBox(height: 16),
            // Role (read-only)
            AppTextField(
              initialValue: user.role.displayName,
              labelText: 'Vai trò',
              prefixIcon: const Icon(Icons.badge_outlined),
              enabled: false,
            ),
            const SizedBox(height: 32),
            // Save button
            AppButton(
              text: 'Lưu thay đổi',
              onPressed: _save,
              isLoading: _isLoading,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
