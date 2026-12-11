import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/reviews/domain/entities/review_eligibility.dart';
import 'package:zayyak/features/reviews/presentation/providers/reviews_providers.dart';
import 'package:zayyak/features/reviews/presentation/screens/submit_review_sheet.dart';
import 'package:zayyak/features/reviews/presentation/widgets/review_card.dart';
import 'package:zayyak/features/reviews/presentation/widgets/star_rating.dart';
import 'package:zayyak/shared/widgets/loading_skeleton.dart';

/// Drop this widget inside the product details ListView.
class ProductReviewsSection extends ConsumerWidget {
  const ProductReviewsSection({
    required this.productId,
    required this.productName,
    required this.avgRating,
    required this.reviewCount,
    super.key,
  });

  final String productId;
  final String productName;
  final double avgRating;
  final int reviewCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(productReviewsProvider(productId));
    final eligibles = ref.watch(myEligibilityProvider).value ?? const [];
    final reviewItems = reviews.value ?? const [];
    final liveReviewCount = reviewItems.length;
    final liveAvgRating = liveReviewCount == 0
        ? avgRating
        : reviewItems.fold<int>(0, (sum, review) => sum + review.rating) /
              liveReviewCount;

    // Check if this customer can review this product
    ReviewEligibility? eligible;
    for (final item in eligibles) {
      if (item.productId == productId && item.canReview) {
        eligible = item;
        break;
      }
    }
    final canReview = eligible != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'التقييمات',
                      style: TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),
                    if (liveAvgRating > 0)
                      StarRating(
                        rating: liveAvgRating,
                        size: 18,
                        reviewCount: liveReviewCount,
                      ),
                  ],
                ),
              ),
              if (canReview)
                OutlinedButton.icon(
                  onPressed: () async {
                    await showSubmitReviewSheet(
                      context,
                      productId: productId,
                      orderId: eligible!.orderId,
                      productName: productName,
                    );
                  },
                  icon: const Icon(Icons.star_outline_rounded, size: 16),
                  label: const Text('قيّم المنتج'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.taupe,
                    side: const BorderSide(color: AppColors.taupe),
                    minimumSize: const Size(128, 52),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    textStyle: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        reviews.when(
          loading: () => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              children: const [
                SkeletonBox(height: 80, radius: AppSpacing.radiusMd),
                SizedBox(height: 8),
                SkeletonBox(height: 80, radius: AppSpacing.radiusMd),
              ],
            ),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              e.toString(),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  'لا توجد تقييمات بعد. كن أول من يقيّم!',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    color: AppColors.mutedText,
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                children: [
                  for (final r in items) ...[
                    ReviewCard(review: r),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
