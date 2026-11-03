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
  });

  final String id;
  final String storeId;

  /// Filled when the product is loaded for customers.
  final String? storeName;
  final String? categoryId;
  final String name;
  final String? description;
  final double basePrice;
  final bool isActive;

  /// color name -> image url
  final Map<String, String> colorImages;
  final List<ProductVariant> variants;

  int get totalStock => variants.fold(0, (sum, v) => sum + v.stock);

  String? get coverImage =>
      colorImages.values.isEmpty ? null : colorImages.values.first;

  @override
  List<Object?> get props => [
        id,
        storeId,
        storeName,
        categoryId,
        name,
        description,
        basePrice,
        isActive,
        colorImages,
        variants,
      ];
}
