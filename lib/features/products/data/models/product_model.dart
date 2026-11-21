import 'package:zayyak/features/products/data/models/product_variant_model.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.storeId,
    required super.name,
    required super.basePrice,
    required super.isActive,
    required super.colorImages,
    required super.variants,
    super.categoryId,
    super.description,
    super.storeName,
    super.avgRating,
    super.reviewCount,
  });

  /// Expects a `products` row with embedded `product_variants(*)`
  /// and optionally `stores(name)`.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawImages = (json['color_images'] as Map?) ?? const {};
    final rawVariants = (json['product_variants'] as List?) ?? const [];
    final store = json['stores'];

    return ProductModel(
      id: json['id'] as String,
      storeId: json['store_id'] as String,
      storeName: store is Map ? store['name'] as String? : null,
      categoryId: json['category_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      basePrice: (json['base_price'] as num).toDouble(),
      isActive: json['is_active'] as bool,
      avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      colorImages: {
        for (final e in rawImages.entries) e.key as String: e.value as String,
      },
      variants: [
        for (final v in rawVariants)
          ProductVariantModel.fromJson(Map<String, dynamic>.from(v as Map)),
      ],
    );
  }
}
