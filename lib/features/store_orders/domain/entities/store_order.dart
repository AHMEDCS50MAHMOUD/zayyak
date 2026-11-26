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
    this.paymentMethod = PaymentMethod.cash,
    this.paymentStatus = PaymentStatus.pending,
    this.deliveryLat,
    this.deliveryLng,
  });

  final String id;
  final OrderStatus status;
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
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;

  /// GPS point of the delivery address (when the customer shared one).
  final double? deliveryLat;
  final double? deliveryLng;

  bool get hasDeliveryGps => deliveryLat != null && deliveryLng != null;

  /// Cash orders only; online payments are confirmed by the payment provider.
  bool get canMarkPaid =>
      paymentMethod == PaymentMethod.cash &&
      paymentStatus != PaymentStatus.paid &&
      status != OrderStatus.cancelled;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);

  @override
  List<Object?> get props => [
        id,
        status,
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
        paymentMethod,
        paymentStatus,
        deliveryLat,
        deliveryLng,
      ];
}
