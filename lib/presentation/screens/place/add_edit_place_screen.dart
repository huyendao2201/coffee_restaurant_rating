import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/enums/place_category.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/utils/snackbar_utils.dart';
import '../../../domain/entities/place_entity.dart';
import '../../../data/providers/repository_providers.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

/// Add/Edit Place screen
class AddEditPlaceScreen extends ConsumerStatefulWidget {
  final PlaceEntity? place;

  const AddEditPlaceScreen({super.key, this.place});

  @override
  ConsumerState<AddEditPlaceScreen> createState() => _AddEditPlaceScreenState();
}

class _AddEditPlaceScreenState extends ConsumerState<AddEditPlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descriptionController = TextEditingController();

  PlaceCategory _selectedCategory = PlaceCategory.coffee;
  List<String> _existingImages = [];
  final List<File> _newImages = [];
  bool _isLoading = false;
  double? _latitude;
  double? _longitude;

  bool get isEditing => widget.place != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _nameController.text = widget.place!.name;
      _addressController.text = widget.place!.address;
      _phoneController.text = widget.place!.phone ?? '';
      _descriptionController.text = widget.place!.description ?? '';
      _selectedCategory = widget.place!.category;
      _existingImages = List.from(widget.place!.images);
      _latitude = widget.place!.latitude;
      _longitude = widget.place!.longitude;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage(
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 80,
    );

    if (images.isNotEmpty) {
      setState(() {
        _newImages.addAll(images.map((xFile) => File(xFile.path)));
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_existingImages.isEmpty && _newImages.isEmpty) {
      SnackbarUtils.showError(context, 'Vui lòng thêm ít nhất 1 ảnh');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        SnackbarUtils.showError(context, 'Vui lòng đăng nhập');
        return;
      }

      List<String> uploadedUrls = [];
      if (_newImages.isNotEmpty) {
        final storageRepo = ref.read(storageRepositoryProvider);
        final result = await storageRepo.uploadImages(
          files: _newImages,
          path: 'places',
        );
        result.fold(
          (error) => throw Exception(error.message),
          (urls) => uploadedUrls = urls,
        );
      }

      final allImages = [..._existingImages, ...uploadedUrls];
      final placeRepo = ref.read(placeRepositoryProvider);

      if (isEditing) {
        final updatedPlace = widget.place!.copyWith(
          name: _nameController.text.trim(),
          address: _addressController.text.trim(),
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
          description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
          category: _selectedCategory,
          images: allImages,
          latitude: _latitude ?? widget.place!.latitude,
          longitude: _longitude ?? widget.place!.longitude,
        );

        final result = await placeRepo.updatePlace(updatedPlace);
        result.fold(
          (error) => SnackbarUtils.showError(context, error.message),
          (_) {
            SnackbarUtils.showSuccess(context, 'Cập nhật quán thành công');
            context.pop();
          },
        );
      } else {
        final newPlace = PlaceEntity(
          id: '',
          name: _nameController.text.trim(),
          address: _addressController.text.trim(),
          latitude: _latitude ?? 10.7769,
          longitude: _longitude ?? 106.6869,
          category: _selectedCategory,
          images: allImages,
          ownerId: user.id,
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
          description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
          avgRating: 0,
          reviewCount: 0,
          isApproved: false,
          createdAt: DateTime.now(),
        );

        final result = await placeRepo.createPlace(newPlace);
        result.fold(
          (error) => SnackbarUtils.showError(context, error.message),
          (_) {
            _showSuccessDialog(context);
          },
        );
      }
    } catch (e) {
      SnackbarUtils.showError(context, 'Có lỗi xảy ra: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: AppColors.success,
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Gửi yêu cầu thành công!',
              style: AppTextStyles.h4,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Quán của bạn đã được gửi đến Admin để duyệt. Bạn sẽ nhận được thông báo khi quán được phê duyệt.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.access_time, size: 20, color: AppColors.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Thời gian duyệt: 1-2 ngày làm việc',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                this.context.go('/my-places');
              },
              child: const Text('Xem quán của tôi'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Chỉnh sửa quán' : 'Thêm quán mới'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Notice for new place
            if (!isEditing)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.info),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Quán của bạn sẽ được gửi đến Admin để duyệt trước khi hiển thị công khai.',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.info),
                      ),
                    ),
                  ],
                ),
              ),
            Text('Hình ảnh', style: AppTextStyles.h4),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  GestureDetector(
                    onTap: _pickImages,
                    child: Container(
                      width: 100,
                      height: 100,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate, size: 32, color: AppColors.primary),
                          SizedBox(height: 4),
                          Text('Thêm ảnh', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  ..._existingImages.map((url) => _buildImageTile(url: url)),
                  ..._newImages.map((file) => _buildImageTile(file: file)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppTextField(
              controller: _nameController,
              labelText: 'Tên quán *',
              hintText: 'Nhập tên quán',
              validator: Validators.name,
            ),
            const SizedBox(height: 16),
            Text('Loại hình *', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PlaceCategory.values.map((category) {
                final isSelected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category.displayName),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedCategory = category);
                    }
                  },
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.textOnPrimary : AppColors.textPrimary,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _addressController,
              labelText: 'Địa chỉ *',
              hintText: 'Nhập địa chỉ quán',
              maxLines: 2,
              validator: Validators.address,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _phoneController,
              labelText: 'Số điện thoại',
              hintText: 'Nhập số điện thoại',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _descriptionController,
              labelText: 'Mô tả',
              hintText: 'Nhập mô tả về quán',
              maxLines: 4,
            ),
            const SizedBox(height: 32),
            AppButton(
              text: isEditing ? 'Cập nhật' : 'Thêm quán',
              onPressed: _submit,
              isLoading: _isLoading,
              width: double.infinity,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildImageTile({String? url, File? file}) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              image: file != null ? FileImage(file) : NetworkImage(url!) as ImageProvider,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 12,
          child: GestureDetector(
            onTap: () {
              setState(() {
                if (url != null) {
                  _existingImages.remove(url);
                } else if (file != null) {
                  _newImages.remove(file);
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 16, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
