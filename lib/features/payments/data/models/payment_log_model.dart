import 'package:zayyak/features/payments/domain/entities/payment_log.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';
import 'package:zayyak/features/payments/domain/entities/payment_status.dart';

class PaymentLogModel extends PaymentLog {
  const PaymentLogModel({
    required super.id,
    required super.orderId,
    required super.status,
    required super.amount,
    required super.method,
    required super.createdAt,
    super.providerRef,
  });

  factory PaymentLogModel.fromJson(Map<String, dynamic> json) {
    return PaymentLogModel(
      id:          json['id'] as String,
      orderId:     json['order_id'] as String,
      status:      PaymentStatus.fromString(json['status'] as String),
      amount:      (json['amount'] as num).toDouble(),
      method:      PaymentMethod.fromString(json['method'] as String),
      createdAt:   DateTime.parse(json['created_at'] as String).toLocal(),
      providerRef: json['provider_ref'] as String?,
    );
  }
}
