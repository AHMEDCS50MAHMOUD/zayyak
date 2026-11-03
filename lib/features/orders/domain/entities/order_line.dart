import 'package:equatable/equatable.dart';

class OrderLine extends Equatable {
  const OrderLine({
    required this.productName,
    required this.size,
    required this.color,
    required this.unitPrice,
    required this.quantity,
  });

  final String productName;
  final String size;
  final String color;
  final double unitPrice;
  final int quantity;

  @override
  List<Object?> get props => [productName, size, color, unitPrice, quantity];
}
