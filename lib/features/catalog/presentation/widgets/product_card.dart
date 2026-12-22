import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/reviews/presentation/widgets/star_rating.dart';
import 'package:zayyak/shared/widgets/price_widget.dart';
import 'package:zayyak/shared/widgets/zayyak_network_image.dart';

/// Grid card: the photo is the card. No border, no shadow; the text sits
/// directly under the image.
class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, super.key});

  final Product product;

  /// Width / height of one grid cell: a 3:4 photo plus the text block.
  /// Every product grid uses this so photos keep the same proportions.
  static const double gridAspectRatio = 0.6;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.product, extra: product),
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _Photo(product: product)),
          const SizedBox(height: 10),
          _Info(product: product),
        ],
      ),
    );
  }
}

/// Carousel card: same look, fixed width, 3:4 photo.
class ProductCardHorizontal extends StatelessWidget {
  const ProductCardHorizontal({required this.product, super.key});

  final Product product;

  static const double width = 164;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.product, extra: product),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(aspectRatio: 3 / 4, child: _Photo(product: product)),
            const SizedBox(height: 10),
            _Info(product: product),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final soldOut = product.totalStock == 0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ZayyakNetworkImage(url: product.coverImage),
          if (soldOut)
            ColoredBox(
              color: AppColors.ivory.withValues(alpha: 0.7),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.forest,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusCircle,
                    ),
                  ),
                  child: const Text(
                    'نفد المخزون',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ivory,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final store = product.storeName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (store != null)
          Text(
            store,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 11,
              color: AppColors.secondaryText,
            ),
          ),
        Text(
          product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.charcoal,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 2),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PriceWidget(price: product.basePrice),
            if (product.reviewCount > 0)
              StarRating(
                rating: product.avgRating,
                size: 12,
                reviewCount: product.reviewCount,
              ),
          ],
        ),
      ],
    );
  }
}
