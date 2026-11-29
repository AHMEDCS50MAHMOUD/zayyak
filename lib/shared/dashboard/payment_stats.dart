import 'package:equatable/equatable.dart';

class PaymentStats extends Equatable {
  const PaymentStats({
    required this.paidCount,
    required this.paidAmount,
    required this.unpaidCount,
    required this.unpaidAmount,
    required this.failedCount,
    required this.refundedCount,
    required this.cashCount,
    required this.cashAmount,
    required this.onlineCount,
    required this.onlineAmount,
  });

  final int paidCount;
  final double paidAmount;
  final int unpaidCount;
  final double unpaidAmount;
  final int failedCount;
  final int refundedCount;
  final int cashCount;
  final double cashAmount;
  final int onlineCount;
  final double onlineAmount;

  /// Share of the money already collected (0..1).
  double get collectedShare {
    final total = paidAmount + unpaidAmount;
    return total == 0 ? 0 : paidAmount / total;
  }

  @override
  List<Object?> get props => [
        paidCount,
        paidAmount,
        unpaidCount,
        unpaidAmount,
        failedCount,
        refundedCount,
        cashCount,
        cashAmount,
        onlineCount,
        onlineAmount,
      ];
}

class DailyPoint extends Equatable {
  const DailyPoint({
    required this.day,
    required this.orders,
    required this.sales,
  });

  final DateTime day;
  final int orders;
  final double sales;

  @override
  List<Object?> get props => [day, orders, sales];
}
