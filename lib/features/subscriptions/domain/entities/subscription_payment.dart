import 'package:equatable/equatable.dart';

class SubscriptionPayment extends Equatable {
  const SubscriptionPayment({
    required this.id,
    required this.storeId,
    required this.amount,
    required this.months,
    required this.paidAt,
    required this.periodEndAfter,
  });

  final String id;
  final String storeId;
  final double amount;
  final int months;
  final DateTime paidAt;
  final DateTime periodEndAfter;

  @override
  List<Object?> get props =>
      [id, storeId, amount, months, paidAt, periodEndAfter];
}
