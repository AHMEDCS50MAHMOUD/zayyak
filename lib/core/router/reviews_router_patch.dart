// ─────────────────────────────────────────────────────────────────────────────
// PATCH — product_details_screen.dart
// Add ProductReviewsSection at the bottom of the product details ListView
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. New import in product_details_screen.dart:
//    import 'package:zayyak/features/reviews/presentation/widgets/product_reviews_section.dart';
//    import 'package:zayyak/features/reviews/presentation/widgets/star_rating.dart';
//
// 2. In the product details ListView, after the description/sizes section add:
//    ProductReviewsSection(
//      productId:   _product.id,
//      productName: _product.name,
//      avgRating:   _product.avgRating,   // add avgRating to Product entity
//      reviewCount: _product.reviewCount, // add reviewCount to Product entity
//    ),
//
// 3. In product.dart entity, add:
//    final double avgRating;
//    final int reviewCount;
//
// 4. In product_model.dart fromJson, add:
//    avgRating:   (json['avg_rating'] as num?)?.toDouble() ?? 0,
//    reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
//
// 5. In product card widgets, add StarRating under the price:
//    if (product.reviewCount > 0)
//      StarRating(
//        rating: product.avgRating,
//        size: 12,
//        reviewCount: product.reviewCount,
//      ),
// ─────────────────────────────────────────────────────────────────────────────
