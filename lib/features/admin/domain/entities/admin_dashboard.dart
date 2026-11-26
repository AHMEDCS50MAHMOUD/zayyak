import 'package:equatable/equatable.dart';

class CustomerStats extends Equatable {
  const CustomerStats({required this.total, required this.newInRange});
  final int total;
  final int newInRange;

  @override
  List<Object?> get props => [total, newInRange];
}

class StoreStats extends Equatable {
  const StoreStats({
    required this.total,
    required this.pending,
    required this.active,
    required this.suspended,
    required this.rejected,
    required this.newInRange,
  });

  final int total;
  final int pending;
  final int active;
  final int suspended;
  final int rejected;
  final int newInRange;

  @override
  List<Object?> get props =>
      [total, pending, active, suspended, rejected, newInRange];
}

class SubscriptionStats extends Equatable {
  const SubscriptionStats({
    required this.active,
    required this.expired,
    required this.expiringSoon,
    required this.revenueInRange,
    required this.revenueTotal,
  });

  final int active;
  final int expired;
  final int expiringSoon;
  final double revenueInRange;
  final double revenueTotal;

  @override
  List<Object?> get props =>
      [active, expired, expiringSoon, revenueInRange, revenueTotal];
}

class OrderStats extends Equatable {
  const OrderStats({
    required this.count,
    required this.cancelled,
    required this.sales,
    required this.commission,
    required this.pending,
    required this.confirmed,
    required this.shipped,
    required this.delivered,
  });

  /// Orders that count as business (cancelled ones are not included).
  final int count;
  final int cancelled;
  final double sales;
  final double commission;
  final int pending;
  final int confirmed;
  final int shipped;
  final int delivered;

  @override
  List<Object?> get props => [
        count,
        cancelled,
        sales,
        commission,
        pending,
        confirmed,
        shipped,
        delivered,
      ];
}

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

enum ActivityType {
  order,
  store,
  subscriptionPayment,
  review;

  static ActivityType fromString(String value) => switch (value) {
        'store' => ActivityType.store,
        'subscription_payment' => ActivityType.subscriptionPayment,
        'review' => ActivityType.review,
        _ => ActivityType.order,
      };
}

class ActivityItem extends Equatable {
  const ActivityItem({
    required this.type,
    required this.at,
    required this.storeName,
    required this.refId,
    this.personName,
    this.amount,
    this.rating,
  });

  final ActivityType type;
  final DateTime at;
  final String storeName;
  final String refId;
  final String? personName;
  final double? amount;
  final int? rating;

  @override
  List<Object?> get props =>
      [type, at, storeName, refId, personName, amount, rating];
}

/// Everything the admin dashboard shows for one [DashboardRange].
class AdminDashboard extends Equatable {
  const AdminDashboard({
    required this.customers,
    required this.stores,
    required this.subscriptions,
    required this.orders,
    required this.payments,
    required this.daily,
    required this.recent,
  });

  final CustomerStats customers;
  final StoreStats stores;
  final SubscriptionStats subscriptions;
  final OrderStats orders;
  final PaymentStats payments;
  final List<DailyPoint> daily;
  final List<ActivityItem> recent;

  @override
  List<Object?> get props =>
      [customers, stores, subscriptions, orders, payments, daily, recent];
}
