import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/enums/report_type.dart';
import '../../../shared/utils/snackbar_utils.dart';
import '../../viewmodels/auth_viewmodel.dart';

/// Report screen for reporting places or reviews
class ReportScreen extends ConsumerStatefulWidget {
  final String? placeId;
  final String? reviewId;
  final String? placeName;

  const ReportScreen({
    super.key,
    this.placeId,
    this.reviewId,
    this.placeName,
  });

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  ReportType _selectedType = ReportType.wrongInfo;
  bool _isLoading = false;
  String? _placeName;

  @override
  void initState() {
    super.initState();
    _placeName = widget.placeName;
    if (_placeName == null && widget.placeId != null) {
      _loadPlaceName();
    }
  }

  Future<void> _loadPlaceName() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('places')
          .doc(widget.placeId)
          .get();
      if (doc.exists && mounted) {
        setState(() {
          _placeName = doc.data()?['name'] ?? 'Quán';
        });
      }
    } catch (e) {
      debugPrint('Error loading place name: $e');
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(currentUserProvider);
    if (user == null) {
      SnackbarUtils.showError(context, 'Vui lòng đăng nhập để gửi báo cáo');
      return;
    }

    if (widget.placeId == null) {
      SnackbarUtils.showError(context, 'Không tìm thấy thông tin quán');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('reports').add({
        'placeId': widget.placeId,
        'placeName': _placeName ?? '',
        'reviewId': widget.reviewId,
        'userId': user.id,
        'userName': user.name ?? user.email,
        'type': _selectedType.name,
        'message': _messageController.text.trim(),
        'status': ReportStatus.pending.name,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Đã gửi báo cáo thành công');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Có lỗi xảy ra: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Báo cáo vi phạm'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Place info
            if (_placeName != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.store, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Báo cáo về quán:', style: AppTextStyles.caption),
                          Text(_placeName!, style: AppTextStyles.labelLarge),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
            Text(
              'Loại báo cáo',
              style: AppTextStyles.labelLarge,
            ),
            const SizedBox(height: 12),
            ...ReportType.values.map((type) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: RadioListTile<ReportType>(
                  title: Text(type.displayName, style: AppTextStyles.labelMedium),
                  subtitle: Text(type.description, style: AppTextStyles.caption),
                  value: type,
                  groupValue: _selectedType,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedType = value);
                    }
                  },
                  activeColor: AppColors.primary,
                ),
              );
            }),
            const SizedBox(height: 24),
            Text(
              'Mô tả chi tiết',
              style: AppTextStyles.labelLarge,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _messageController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Nhập mô tả chi tiết về vấn đề...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: AppColors.surface,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập mô tả';
                }
                if (value.trim().length < 10) {
                  return 'Mô tả phải có ít nhất 10 ký tự';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitReport,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Gửi báo cáo'),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Báo cáo của bạn sẽ được admin xem xét và xử lý trong thời gian sớm nhất.',
              style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
