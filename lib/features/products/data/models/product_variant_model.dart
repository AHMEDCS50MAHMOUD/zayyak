import 'package:zayyak/features/products/domain/entities/product_variant.dart';

class ProductVariantModel extends ProductVariant {
  const ProductVariantModel({
    required super.size,
    required super.color,
    required super.stock,
    super.id,
    super.priceOverride,
  });

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    return ProductVariantModel(
      id: json['id'] as String?,
      size: json['size'] as String,
      color: json['color'] as String,
      stock: (json['stock'] as num).toInt(),
      priceOverride: (json['price_override'] as num?)?.toDouble(),
    );
  }

  static Map<String, dynamic> toRpcJson(ProductVariant v) => {
        'size': v.size,
        'color': v.color,
        'stock': v.stock,
        'price_override': v.priceOverride,
      };
}
