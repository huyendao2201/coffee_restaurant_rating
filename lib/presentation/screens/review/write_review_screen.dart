import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/utils/snackbar_utils.dart';
import '../../../domain/entities/review_entity.dart';
import '../../../data/providers/repository_providers.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/review_viewmodel.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/rating_bar.dart';

/// Write Review screen
class WriteReviewScreen extends ConsumerStatefulWidget {
  final String placeId;
  final ReviewEntity? existingReview; // null for new, non-null for edit

  const WriteReviewScreen({
    super.key,
    required this.placeId,
    this.existingReview,
  });

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  final _commentController = TextEditingController();
  double _rating = 5.0;
  List<String> _existingImages = [];
  List<File> _newImages = [];
  bool _isLoading = false;

  bool get isEditing => widget.existingReview != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _commentController.text = widget.existingReview!.comment;
      _rating = widget.existingReview!.rating;
      _existingImages = List.from(widget.existingReview!.images);
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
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

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _newImages.add(File(image.path));
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: const Text('Chụp ảnh'),
                subtitle: const Text('Sử dụng camera để chụp ảnh mới'),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.purple.shade400,
                  child: const Icon(Icons.photo_library, color: Colors.white),
                ),
                title: const Text('Chọn từ thư viện'),
                subtitle: const Text('Chọn ảnh có sẵn trong máy'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImages();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _removeExistingImage(int index) {
    setState(() {
      _existingImages.removeAt(index);
    });
  }

  void _removeNewImage(int index) {
    setState(() {
      _newImages.removeAt(index);
    });
  }

  Future<void> _submit() async {
    if (_commentController.text.trim().isEmpty) {
      SnackbarUtils.showError(context, 'Vui lòng nhập nội dung đánh giá');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        SnackbarUtils.showError(context, 'Vui lòng đăng nhập');
        return;
      }

      // Upload new images
      List<String> uploadedUrls = [];
      if (_newImages.isNotEmpty) {
        final storageRepo = ref.read(storageRepositoryProvider);
        final result = await storageRepo.uploadImages(
          files: _newImages,
          path: 'reviews',
        );
        result.fold(
          (error) => throw Exception(error.message),
          (urls) => uploadedUrls = urls,
        );
      }

      final allImages = [..._existingImages, ...uploadedUrls];
      final reviewsNotifier = ref.read(reviewsViewModelProvider(widget.placeId).notifier);

      if (isEditing) {
        // Update review
        final success = await reviewsNotifier.editReview(
          reviewId: widget.existingReview!.id,
          rating: _rating,
          comment: _commentController.text.trim(),
          images: allImages,
        );

        if (success && mounted) {
          SnackbarUtils.showSuccess(context, 'Cập nhật đánh giá thành công');
          context.pop();
        }
      } else {
        // Create new review
        final success = await reviewsNotifier.addReview(
          rating: _rating,
          comment: _commentController.text.trim(),
          images: allImages,
        );

        if (success && mounted) {
          SnackbarUtils.showSuccess(context, 'Đánh giá thành công');
          context.pop();
        }
      }
    } catch (e) {
      SnackbarUtils.showError(context, 'Có lỗi xảy ra: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Chỉnh sửa đánh giá' : 'Viết đánh giá'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _submit,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Đăng'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rating section
            Center(
              child: Column(
                children: [
                  Text(
                    'Đánh giá của bạn',
                    style: AppTextStyles.h4,
                  ),
                  const SizedBox(height: 16),
                  RatingInput(
                    rating: _rating,
                    size: 44,
                    onRatingChanged: (rating) {
                      setState(() => _rating = rating);
                    },
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _getRatingColor(_rating).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getRatingText(_rating),
                      style: AppTextStyles.labelLarge.copyWith(
                        color: _getRatingColor(_rating),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Comment section
            Text('Nhận xét', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              maxLines: 5,
              maxLength: 1000,
              decoration: InputDecoration(
                hintText: 'Chia sẻ trải nghiệm của bạn về quán này...',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textTertiary,
                ),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Images section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Hình ảnh (${_existingImages.length + _newImages.length})', style: AppTextStyles.labelLarge),
                Row(
                  children: [
                    IconButton(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.camera_alt, color: AppColors.primary),
                      tooltip: 'Chụp ảnh',
                    ),
                    IconButton(
                      onPressed: _pickImages,
                      icon: const Icon(Icons.photo_library, color: AppColors.primary),
                      tooltip: 'Chọn từ thư viện',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_existingImages.isNotEmpty || _newImages.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    // Add more button
                    GestureDetector(
                      onTap: _showImageSourceDialog,
                      child: Container(
                        width: 100,
                        height: 100,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary, width: 2),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, color: AppColors.primary, size: 28),
                            SizedBox(height: 4),
                            Text('Thêm ảnh', style: TextStyle(color: AppColors.primary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    // Existing images
                    ..._existingImages.asMap().entries.map((entry) {
                      return _ImageTile(
                        imageUrl: entry.value,
                        onRemove: () => _removeExistingImage(entry.key),
                      );
                    }),
                    // New images
                    ..._newImages.asMap().entries.map((entry) {
                      return _ImageTile(
                        file: entry.value,
                        onRemove: () => _removeNewImage(entry.key),
                      );
                    }),
                  ],
                ),
              )
            else
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 24,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.purple.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.photo_library,
                                size: 24,
                                color: Colors.purple.shade400,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Chụp ảnh hoặc chọn từ thư viện',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 32),
            // Submit button
            AppButton(
              text: isEditing ? 'Cập nhật' : 'Đăng đánh giá',
              onPressed: _submit,
              isLoading: _isLoading,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  String _getRatingText(double rating) {
    if (rating >= 4.5) return 'Tuyệt vời! 🌟';
    if (rating >= 4) return 'Rất tốt 😊';
    if (rating >= 3) return 'Bình thường 😐';
    if (rating >= 2) return 'Không hài lòng 😕';
    if (rating >= 1) return 'Tệ 😞';
    return 'Chưa đánh giá';
  }

  Color _getRatingColor(double rating) {
    if (rating >= 4.5) return const Color(0xFF4CAF50); // Green
    if (rating >= 4) return const Color(0xFF8BC34A); // Light Green
    if (rating >= 3) return const Color(0xFFFFC107); // Amber
    if (rating >= 2) return const Color(0xFFFF9800); // Orange
    if (rating >= 1) return const Color(0xFFF44336); // Red
    return AppColors.textTertiary;
  }
}

class _ImageTile extends StatelessWidget {
  final String? imageUrl;
  final File? file;
  final VoidCallback onRemove;

  const _ImageTile({
    this.imageUrl,
    this.file,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 80,
          height: 80,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              image: file != null
                  ? FileImage(file!) as ImageProvider
                  : NetworkImage(imageUrl!),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 12,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
