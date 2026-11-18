import 'package:zayyak/features/subscriptions/domain/entities/subscription_payment.dart';

class SubscriptionPaymentModel extends SubscriptionPayment {
  const SubscriptionPaymentModel({
    required super.id,
    required super.storeId,
    required super.amount,
    required super.months,
    required super.paidAt,
    required super.periodEndAfter,
  });

  factory SubscriptionPaymentModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPaymentModel(
      id: json['id'] as String,
      storeId: json['store_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      months: (json['months'] as num).toInt(),
      paidAt: DateTime.parse(json['paid_at'] as String).toLocal(),
      periodEndAfter:
          DateTime.parse(json['period_end_after'] as String).toLocal(),
    );
  }
}
