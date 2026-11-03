import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.variantId,
    required this.productId,
    required this.storeId,
    required this.storeName,
    required this.productName,
    required this.size,
    required this.color,
    required this.unitPrice,
    required this.quantity,
    required this.maxQuantity,
    this.imageUrl,
  });

  final String variantId;
  final String productId;
  final String storeId;
  final String storeName;
  final String productName;
  final String size;
  final String color;
  final double unitPrice;
  final int quantity;

  /// Stock when the item was added (the server still validates at checkout).
  final int maxQuantity;
  final String? imageUrl;

  double get lineTotal => unitPrice * quantity;

  CartItem copyWith({int? quantity, int? maxQuantity}) => CartItem(
        variantId: variantId,
        productId: productId,
        storeId: storeId,
        storeName: storeName,
        productName: productName,
        size: size,
        color: color,
        unitPrice: unitPrice,
        quantity: quantity ?? this.quantity,
        maxQuantity: maxQuantity ?? this.maxQuantity,
        imageUrl: imageUrl,
      );

  @override
  List<Object?> get props => [
        variantId,
        productId,
        storeId,
        storeName,
        productName,
        size,
        color,
        unitPrice,
        quantity,
        maxQuantity,
        imageUrl,
      ];
}
