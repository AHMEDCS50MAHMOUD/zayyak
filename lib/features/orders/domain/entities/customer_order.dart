import 'package:equatable/equatable.dart';
import 'package:zayyak/features/orders/domain/entities/order_line.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';

/// One store's part of a checkout, as seen by the customer.
class CustomerOrder extends Equatable {
  const CustomerOrder({
    required this.id,
    required this.checkoutId,
    required this.storeName,
    required this.status,
    required this.subtotal,
    required this.discount,
    required this.shippingFee,
    required this.total,
    required this.createdAt,
    required this.lines,
  });

  final String id;
  final String checkoutId;
  final String storeName;
  final OrderStatus status;
  final double subtotal;
  final double discount;
  final double shippingFee;
  final double total;
  final DateTime createdAt;
  final List<OrderLine> lines;

  bool get canCancel => status == OrderStatus.pending;

  @override
  List<Object?> get props => [
        id,
        checkoutId,
        storeName,
        status,
        subtotal,
        discount,
        shippingFee,
        total,
        createdAt,
        lines,
      ];
}
