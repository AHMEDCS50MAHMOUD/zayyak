import 'package:equatable/equatable.dart';
import 'package:zayyak/shared/dashboard/payment_stats.dart';

class SubscriptionSummary extends Equatable {
  const SubscriptionSummary({
    required this.planName,
    required this.monthlyPrice,
    required this.endsAt,
    required this.daysRemaining,
    required this.isActive,
    required this.expiringSoon,
  });

  final String planName;
  final double monthlyPrice;
  final DateTime endsAt;
  final double daysRemaining;
  final bool isActive;
  final bool expiringSoon;

  bool get isExpired => !isActive;

  /// Whole days left, never negative.
  int get daysLeft => daysRemaining <= 0 ? 0 : daysRemaining.ceil();

  @override
  List<Object?> get props =>
      [planName, monthlyPrice, endsAt, daysRemaining, isActive, expiringSoon];
}

/// Orders waiting for the owner right now (all dates).
class OpenOrders extends Equatable {
  const OpenOrders({
    required this.pending,
    required this.confirmed,
    required this.shipped,
  });

  final int pending;
  final int confirmed;
  final int shipped;

  int get total => pending + confirmed + shipped;

  @override
  List<Object?> get props => [pending, confirmed, shipped];
}

class OrdersSummary extends Equatable {
  const OrdersSummary({
    required this.count,
    required this.cancelled,
    required this.sales,
    required this.commission,
    required this.net,
    required this.average,
    required this.pending,
    required this.confirmed,
    required this.shipped,
    required this.delivered,
  });

  /// Orders that count as business (cancelled ones excluded), in the range.
  final int count;
  final int cancelled;
  final double sales;
  final double commission;

  /// Sales minus the platform commission.
  final double net;
  final double average;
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
        net,
        average,
        pending,
        confirmed,
        shipped,
        delivered,
      ];
}

class StockItem extends Equatable {
  const StockItem({
    required this.productId,
    required this.productName,
    required this.color,
    required this.size,
    required this.stock,
  });

  final String productId;
  final String productName;
  final String color;
  final String size;
  final int stock;

  bool get isOut => stock <= 0;

  @override
  List<Object?> get props => [productId, productName, color, size, stock];
}

class StockSummary extends Equatable {
  const StockSummary({
    required this.outOfStock,
    required this.lowStock,
    required this.totalUnits,
    required this.items,
  });

  final int outOfStock;
  final int lowStock;
  final int totalUnits;

  /// The variants that need attention, lowest stock first (at most 15).
  final List<StockItem> items;

  bool get hasAlerts => outOfStock + lowStock > 0;

  @override
  List<Object?> get props => [outOfStock, lowStock, totalUnits, items];
}

class ReviewItem extends Equatable {
  const ReviewItem({
    required this.rating,
    required this.productName,
    required this.createdAt,
    this.comment,
    this.reviewerName,
  });

  final int rating;
  final String productName;
  final DateTime createdAt;
  final String? comment;
  final String? reviewerName;

  @override
  List<Object?> get props =>
      [rating, productName, createdAt, comment, reviewerName];
}

class ReviewsSummary extends Equatable {
  const ReviewsSummary({
    required this.average,
    required this.count,
    required this.recent,
  });

  final double average;
  final int count;
  final List<ReviewItem> recent;

  @override
  List<Object?> get props => [average, count, recent];
}

/// Everything the store owner's dashboard shows for one period.
class StoreDashboard extends Equatable {
  const StoreDashboard({
    required this.storeName,
    required this.openOrders,
    required this.orders,
    required this.payments,
    required this.daily,
    required this.stock,
    required this.reviews,
    this.subscription,
  });

  final String storeName;

  /// null when the store has no subscription record yet.
  final SubscriptionSummary? subscription;
  final OpenOrders openOrders;
  final OrdersSummary orders;
  final PaymentStats payments;
  final List<DailyPoint> daily;
  final StockSummary stock;
  final ReviewsSummary reviews;

  @override
  List<Object?> get props => [
        storeName,
        subscription,
        openOrders,
        orders,
        payments,
        daily,
        stock,
        reviews,
      ];
}
