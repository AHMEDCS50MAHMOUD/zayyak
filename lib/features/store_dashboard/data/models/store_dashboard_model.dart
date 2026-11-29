import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';
import 'package:zayyak/shared/dashboard/payment_stats.dart';

int _i(Object? v) => (v as num?)?.toInt() ?? 0;
double _d(Object? v) => (v as num?)?.toDouble() ?? 0;
Map<String, dynamic> _m(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

/// Parses the jsonb returned by the `store_dashboard` RPC.
class StoreDashboardModel extends StoreDashboard {
  const StoreDashboardModel({
    required super.storeName,
    required super.openOrders,
    required super.orders,
    required super.payments,
    required super.daily,
    required super.stock,
    required super.reviews,
    super.subscription,
  });

  factory StoreDashboardModel.fromJson(Map<String, dynamic> json) {
    final store = _m(json['store']);
    final sub = json['subscription'];
    final open = _m(json['open_orders']);
    final orders = _m(json['orders']);
    final byStatus = _m(orders['by_status']);
    final pay = _m(json['payments']);
    final stock = _m(json['stock']);
    final reviews = _m(json['reviews']);

    return StoreDashboardModel(
      storeName: (store['name'] as String?) ?? '',
      subscription: sub is Map
          ? SubscriptionSummary(
              planName: (sub['plan_name'] as String?) ?? '',
              monthlyPrice: _d(sub['monthly_price']),
              endsAt: DateTime.parse(sub['ends_at'] as String).toLocal(),
              daysRemaining: _d(sub['days_remaining']),
              isActive: (sub['is_active'] as bool?) ?? false,
              expiringSoon: (sub['expiring_soon'] as bool?) ?? false,
            )
          : null,
      openOrders: OpenOrders(
        pending: _i(open['pending']),
        confirmed: _i(open['confirmed']),
        shipped: _i(open['shipped']),
      ),
      orders: OrdersSummary(
        count: _i(orders['count']),
        cancelled: _i(orders['cancelled']),
        sales: _d(orders['sales']),
        commission: _d(orders['commission']),
        net: _d(orders['net']),
        average: _d(orders['average']),
        pending: _i(byStatus['pending']),
        confirmed: _i(byStatus['confirmed']),
        shipped: _i(byStatus['shipped']),
        delivered: _i(byStatus['delivered']),
      ),
      payments: PaymentStats(
        paidCount: _i(pay['paid_count']),
        paidAmount: _d(pay['paid_amount']),
        unpaidCount: _i(pay['unpaid_count']),
        unpaidAmount: _d(pay['unpaid_amount']),
        failedCount: _i(pay['failed_count']),
        refundedCount: _i(pay['refunded_count']),
        cashCount: _i(pay['cash_count']),
        cashAmount: _d(pay['cash_amount']),
        onlineCount: _i(pay['online_count']),
        onlineAmount: _d(pay['online_amount']),
      ),
      daily: [
        for (final e in (json['daily'] as List? ?? const []))
          DailyPoint(
            day: DateTime.parse(_m(e)['day'] as String),
            orders: _i(_m(e)['orders']),
            sales: _d(_m(e)['sales']),
          ),
      ],
      stock: StockSummary(
        outOfStock: _i(stock['out_of_stock']),
        lowStock: _i(stock['low_stock']),
        totalUnits: _i(stock['total_units']),
        items: [
          for (final e in (stock['items'] as List? ?? const []))
            StockItem(
              productId: _m(e)['product_id'] as String,
              productName: (_m(e)['product_name'] as String?) ?? '',
              color: (_m(e)['color'] as String?) ?? '',
              size: (_m(e)['size'] as String?) ?? '',
              stock: _i(_m(e)['stock']),
            ),
        ],
      ),
      reviews: ReviewsSummary(
        average: _d(reviews['average']),
        count: _i(reviews['count']),
        recent: [
          for (final e in (reviews['recent'] as List? ?? const []))
            ReviewItem(
              rating: _i(_m(e)['rating']),
              productName: (_m(e)['product_name'] as String?) ?? '',
              comment: _m(e)['comment'] as String?,
              reviewerName: _m(e)['reviewer_name'] as String?,
              createdAt:
                  DateTime.parse(_m(e)['created_at'] as String).toLocal(),
            ),
        ],
      ),
    );
  }
}
