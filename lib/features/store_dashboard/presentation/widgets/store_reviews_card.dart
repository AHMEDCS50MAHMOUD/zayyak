import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/reviews/presentation/widgets/star_rating.dart';
import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';

/// Average rating and the latest customer reviews on the store's products.
class StoreReviewsCard extends StatelessWidget {
  const StoreReviewsCard({required this.reviews, super.key});

  final ReviewsSummary reviews;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.divider, width: .8),
      ),
      child: reviews.count == 0
          ? const Text(
              'لا توجد تقييمات على منتجاتك بعد',
              style: TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 13,
                color: AppColors.mutedText,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      reviews.average.toStringAsFixed(1),
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StarRating(
                          rating: reviews.average,
                          size: 18,
                          showValue: false,
                        ),
                        Text(
                          '${formatCount(reviews.count)} تقييم',
                          style: const TextStyle(
                            fontFamily: AppFonts.family,
                            fontSize: 11,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: AppSpacing.lg),
                for (var i = 0; i < reviews.recent.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.md),
                  _ReviewRow(item: reviews.recent[i]),
                ],
              ],
            ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.item});

  final ReviewItem item;

  @override
  Widget build(BuildContext context) {
    final name = item.reviewerName;
    final comment = item.comment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StarRating(rating: item.rating.toDouble(), size: 14, showValue: false),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${name == null || name.isEmpty ? 'عميل' : name} · '
                '${item.productName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.charcoal,
                ),
              ),
            ),
            Text(
              formatShortDate(item.createdAt),
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 11,
                color: AppColors.lightText,
              ),
            ),
          ],
        ),
        if (comment != null && comment.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              comment,
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 13,
                color: AppColors.charcoal,
                height: 1.5,
              ),
            ),
          ),
      ],
    );
  }
}
