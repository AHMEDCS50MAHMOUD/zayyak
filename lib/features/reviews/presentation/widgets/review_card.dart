import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/reviews/domain/entities/product_review.dart';
import 'package:zayyak/features/reviews/presentation/widgets/star_rating.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    required this.review,
    this.onHide,
    this.onShow,
    super.key,
  });

  final ProductReview review;
  final VoidCallback? onHide;
  final VoidCallback? onShow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.divider, width: .8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.taupe.withValues(alpha: 0.15),
                child: Text(
                  (review.customerName?.isNotEmpty == true)
                      ? review.customerName![0].toUpperCase()
                      : '؟',
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontWeight: FontWeight.w700,
                    color: AppColors.taupe,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.customerName ?? 'عميل',
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.charcoal,
                      ),
                    ),
                    Text(
                      formatDateTime(review.createdAt),
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 10,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              StarRating(rating: review.rating.toDouble(), showValue: false),
              // Admin moderation
              if (onHide != null || onShow != null)
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'hide') onHide?.call();
                    if (v == 'show') onShow?.call();
                  },
                  itemBuilder: (_) => [
                    if (review.isVisible)
                      const PopupMenuItem(value: 'hide', child: Text('إخفاء'))
                    else
                      const PopupMenuItem(value: 'show', child: Text('إظهار')),
                  ],
                ),
            ],
          ),
          if (review.comment != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              review.comment!,
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 13,
                color: AppColors.charcoal,
                height: 1.6,
              ),
            ),
          ],
          if (!review.isVisible)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'مخفي',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 10,
                    color: AppColors.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
