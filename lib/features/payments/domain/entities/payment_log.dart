import 'package:equatable/equatable.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';
import 'package:zayyak/features/payments/domain/entities/payment_status.dart';

class PaymentLog extends Equatable {
  const PaymentLog({
    required this.id,
    required this.orderId,
    required this.status,
    required this.amount,
    required this.method,
    required this.createdAt,
    this.providerRef,
  });

  final String id;
  final String orderId;
  final PaymentStatus status;
  final double amount;
  final PaymentMethod method;
  final DateTime createdAt;
  final String? providerRef;

  @override
  List<Object?> get props =>
      [id, orderId, status, amount, method, createdAt, providerRef];
}
