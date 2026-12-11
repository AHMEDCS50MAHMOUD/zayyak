import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/reviews/presentation/widgets/star_rating.dart';
import 'package:zayyak/shared/widgets/loading_skeleton.dart';
import 'package:zayyak/shared/widgets/price_widget.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final soldOut = product.totalStock == 0;

    return GestureDetector(
      onTap: () => context.push(AppRoutes.product, extra: product),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.divider, width: .8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ────────────────────────────────────────────────────
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.radiusMd - 1),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (product.coverImage != null)
                      CachedNetworkImage(
                        imageUrl: product.coverImage!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const SkeletonBox(
                          height: double.infinity,
                          radius: 0,
                        ),
                        errorWidget: (_, __, ___) => Image.network(
                          product.coverImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const _ImagePlaceholder(),
                        ),
                      )
                    else
                      const _ImagePlaceholder(),
                    if (soldOut)
                      Container(
                        color: AppColors.overlay60,
                        child: const Center(
                          child: Text(
                            'نفد المخزون',
                            style: TextStyle(
                              fontFamily: AppFonts.family,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // ── Info ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.storeName != null)
                    Text(
                      product.storeName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 10,
                        color: AppColors.mutedText,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.charcoal,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  PriceWidget(price: product.basePrice),
                  if (product.reviewCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: StarRating(
                        rating: product.avgRating,
                        size: 12,
                        reviewCount: product.reviewCount,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.surface,
    child: Center(
      child: Icon(Icons.image_outlined, size: 32, color: AppColors.border),
    ),
  );
}

/// Horizontal variant: wider, used in carousels.
class ProductCardHorizontal extends StatelessWidget {
  const ProductCardHorizontal({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.product, extra: product),
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.divider, width: .8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.radiusMd - 1),
                ),
                child: product.coverImage != null
                    ? CachedNetworkImage(
                        imageUrl: product.coverImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (_, __) => const SkeletonBox(
                          height: double.infinity,
                          radius: 0,
                        ),
                        errorWidget: (_, __, ___) => Image.network(
                          product.coverImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) =>
                              const _ImagePlaceholder(),
                        ),
                      )
                    : const _ImagePlaceholder(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  PriceWidget(price: product.basePrice),
                  if (product.reviewCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: StarRating(
                        rating: product.avgRating,
                        size: 12,
                        reviewCount: product.reviewCount,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
