import 'package:flutter/material.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';

/// Rating display widget
class RatingBar extends StatelessWidget {
  final double rating;
  final double size;
  final bool showValue;
  final int? reviewCount;

  const RatingBar({
    super.key,
    required this.rating,
    this.size = 16,
    this.showValue = true,
    this.reviewCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (index) {
          final starValue = index + 1;
          IconData icon;
          Color color;

          if (rating >= starValue) {
            icon = Icons.star;
            color = AppColors.ratingStar;
          } else if (rating >= starValue - 0.5) {
            icon = Icons.star_half;
            color = AppColors.ratingStar;
          } else {
            icon = Icons.star_border;
            color = AppColors.ratingStarEmpty;
          }

          return Icon(icon, size: size, color: color);
        }),
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewCount)',
            style: AppTextStyles.caption,
          ),
        ],
      ],
    );
  }
}

/// Interactive rating input widget with half-star support
class RatingInput extends StatefulWidget {
  final double rating;
  final ValueChanged<double> onRatingChanged;
  final double size;
  final bool allowHalfRating;

  const RatingInput({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.size = 40,
    this.allowHalfRating = true,
  });

  @override
  State<RatingInput> createState() => _RatingInputState();
}

class _RatingInputState extends State<RatingInput> {
  double _currentRating = 0;

  @override
  void initState() {
    super.initState();
    _currentRating = widget.rating;
  }

  @override
  void didUpdateWidget(RatingInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rating != widget.rating) {
      _currentRating = widget.rating;
    }
  }

  void _handleTap(int starIndex, Offset localPosition, double starWidth) {
    double newRating;
    if (widget.allowHalfRating) {
      // Nếu tap vào nửa trái của sao -> nửa sao, nửa phải -> sao đầy
      final isLeftHalf = localPosition.dx < starWidth / 2;
      newRating = starIndex + (isLeftHalf ? 0.5 : 1.0);
    } else {
      newRating = (starIndex + 1).toDouble();
    }
    setState(() => _currentRating = newRating);
    widget.onRatingChanged(newRating);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (index) {
            IconData icon;
            Color color;

            if (_currentRating >= index + 1) {
              icon = Icons.star;
              color = AppColors.ratingStar;
            } else if (_currentRating >= index + 0.5) {
              icon = Icons.star_half;
              color = AppColors.ratingStar;
            } else {
              icon = Icons.star_border;
              color = AppColors.ratingStarEmpty;
            }

            return GestureDetector(
              onTapDown: (details) {
                _handleTap(index, details.localPosition, widget.size + 8);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  icon,
                  size: widget.size,
                  color: color,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        // Hiển thị số rating hiện tại
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.ratingStar.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, color: AppColors.ratingStar, size: 20),
              const SizedBox(width: 4),
              Text(
                _currentRating.toStringAsFixed(1),
                style: AppTextStyles.h4.copyWith(
                  color: AppColors.ratingStar,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' / 5.0',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
