import 'package:equatable/equatable.dart';
import 'package:zayyak/features/products/domain/entities/product_variant.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.storeId,
    required this.name,
    required this.basePrice,
    required this.isActive,
    required this.colorImages,
    required this.variants,
    this.categoryId,
    this.description,
    this.storeName,
    this.avgRating = 0,
    this.reviewCount = 0,
  });

  final String id;
  final String storeId;

  /// Filled when the product is loaded for customers.
  final String? storeName;

  /// Average of the visible reviews (0 when there are none).
  final double avgRating;
  final int reviewCount;
  final String? categoryId;
  final String name;
  final String? description;
  final double basePrice;
  final bool isActive;

  /// color name -> image url
  final Map<String, String> colorImages;
  final List<ProductVariant> variants;

  int get totalStock => variants.fold(0, (sum, v) => sum + v.stock);

  String? get coverImage {
    if (colorImages.isEmpty) return null;
    for (final val in colorImages.values) {
      final trimmed = val.trim();
      if (trimmed.isNotEmpty && trimmed != 'null') return trimmed;
    }
    return null;
  }

  @override
  List<Object?> get props => [
        id,
        storeId,
        storeName,
        avgRating,
        reviewCount,
        categoryId,
        name,
        description,
        basePrice,
        isActive,
        colorImages,
        variants,
      ];
}
