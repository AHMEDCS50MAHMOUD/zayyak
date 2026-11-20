import 'package:equatable/equatable.dart';
import 'package:zayyak/features/orders/domain/entities/order_line.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';
import 'package:zayyak/features/payments/domain/entities/payment_status.dart';

/// An order as seen by the store that must fulfil it.
class StoreOrder extends Equatable {
  const StoreOrder({
    required this.id,
    required this.status,
    this.paymentMethod = PaymentMethod.cash,
    this.paymentStatus = PaymentStatus.pending,
    required this.subtotal,
    required this.discount,
    required this.shippingFee,
    required this.total,
    required this.commissionAmount,
    required this.createdAt,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.city,
    required this.lines,
    this.notes,
  });

  final String id;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final double subtotal;
  final double discount;
  final double shippingFee;
  final double total;
  final double commissionAmount;
  final DateTime createdAt;
  final String customerName;
  final String customerPhone;
  final String address;
  final String city;
  final String? notes;
  final List<OrderLine> lines;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);

  @override
  List<Object?> get props => [
        id,
        status,
        paymentMethod,
        paymentStatus,
        subtotal,
        discount,
        shippingFee,
        total,
        commissionAmount,
        createdAt,
        customerName,
        customerPhone,
        address,
        city,
        notes,
        lines,
      ];
}
