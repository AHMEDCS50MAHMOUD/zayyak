import 'package:zayyak/features/cart/domain/entities/cart_item.dart';

class CartItemModel extends CartItem {
  const CartItemModel({
    required super.variantId,
    required super.productId,
    required super.storeId,
    required super.storeName,
    required super.productName,
    required super.size,
    required super.color,
    required super.unitPrice,
    required super.quantity,
    required super.maxQuantity,
    super.imageUrl,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      variantId: json['variant_id'] as String,
      productId: json['product_id'] as String,
      storeId: json['store_id'] as String,
      storeName: json['store_name'] as String,
      productName: json['product_name'] as String,
      size: json['size'] as String,
      color: json['color'] as String,
      unitPrice: (json['unit_price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
      maxQuantity: (json['max_quantity'] as num).toInt(),
      imageUrl: json['image_url'] as String?,
    );
  }

  static Map<String, dynamic> toJson(CartItem item) => {
        'variant_id': item.variantId,
        'product_id': item.productId,
        'store_id': item.storeId,
        'store_name': item.storeName,
        'product_name': item.productName,
        'size': item.size,
        'color': item.color,
        'unit_price': item.unitPrice,
        'quantity': item.quantity,
        'max_quantity': item.maxQuantity,
        'image_url': item.imageUrl,
      };
}
