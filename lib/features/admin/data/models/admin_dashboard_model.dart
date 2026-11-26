import 'package:zayyak/features/admin/domain/entities/admin_dashboard.dart';

int _i(Object? v) => (v as num?)?.toInt() ?? 0;
double _d(Object? v) => (v as num?)?.toDouble() ?? 0;
Map<String, dynamic> _m(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

/// Parses the jsonb returned by the `admin_dashboard` RPC.
class AdminDashboardModel extends AdminDashboard {
  const AdminDashboardModel({
    required super.customers,
    required super.stores,
    required super.subscriptions,
    required super.orders,
    required super.payments,
    required super.daily,
    required super.recent,
  });

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) {
    final customers = _m(json['customers']);
    final stores = _m(json['stores']);
    final subs = _m(json['subscriptions']);
    final orders = _m(json['orders']);
    final byStatus = _m(orders['by_status']);
    final pay = _m(json['payments']);

    return AdminDashboardModel(
      customers: CustomerStats(
        total: _i(customers['total']),
        newInRange: _i(customers['new_in_range']),
      ),
      stores: StoreStats(
        total: _i(stores['total']),
        pending: _i(stores['pending']),
        active: _i(stores['active']),
        suspended: _i(stores['suspended']),
        rejected: _i(stores['rejected']),
        newInRange: _i(stores['new_in_range']),
      ),
      subscriptions: SubscriptionStats(
        active: _i(subs['active']),
        expired: _i(subs['expired']),
        expiringSoon: _i(subs['expiring_soon']),
        revenueInRange: _d(subs['revenue_in_range']),
        revenueTotal: _d(subs['revenue_total']),
      ),
      orders: OrderStats(
        count: _i(orders['count']),
        cancelled: _i(orders['cancelled']),
        sales: _d(orders['sales']),
        commission: _d(orders['commission']),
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
      recent: [
        for (final e in (json['recent'] as List? ?? const []))
          ActivityItem(
            type: ActivityType.fromString(_m(e)['type'] as String),
            at: DateTime.parse(_m(e)['at'] as String).toLocal(),
            storeName: (_m(e)['store_name'] as String?) ?? '',
            personName: _m(e)['person_name'] as String?,
            amount: (_m(e)['amount'] as num?)?.toDouble(),
            rating: (_m(e)['rating'] as num?)?.toInt(),
            refId: _m(e)['ref_id'] as String,
          ),
      ],
    );
  }
}
