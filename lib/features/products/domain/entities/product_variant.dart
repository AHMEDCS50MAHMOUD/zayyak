import 'package:equatable/equatable.dart';

/// One sellable combination of size + color, with its own stock.
class ProductVariant extends Equatable {
  const ProductVariant({
    required this.size,
    required this.color,
    required this.stock,
    this.id,
    this.priceOverride,
  });

  final String? id;
  final String size;
  final String color;
  final int stock;
  final double? priceOverride;

  @override
  List<Object?> get props => [id, size, color, stock, priceOverride];
}
