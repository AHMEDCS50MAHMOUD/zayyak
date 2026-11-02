import 'package:equatable/equatable.dart';
import 'package:zayyak/features/products/domain/entities/product_variant.dart';

/// What the store owner submits when creating or editing a product.
class ProductDraft extends Equatable {
  const ProductDraft({
    required this.storeId,
    required this.name,
    required this.basePrice,
    required this.isActive,
    required this.colorImages,
    required this.variants,
    this.id,
    this.categoryId,
    this.description,
  });

  /// null = create a new product.
  final String? id;
  final String storeId;
  final String? categoryId;
  final String name;
  final String? description;
  final double basePrice;
  final bool isActive;
  final Map<String, String> colorImages;
  final List<ProductVariant> variants;

  @override
  List<Object?> get props => [
        id,
        storeId,
        categoryId,
        name,
        description,
        basePrice,
        isActive,
        colorImages,
        variants,
      ];
}
