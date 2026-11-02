import 'package:zayyak/features/admin/domain/entities/admin_overview.dart';

class AdminOverviewModel extends AdminOverview {
  const AdminOverviewModel({
    required super.storesTotal,
    required super.storesActive,
    required super.storesPending,
    required super.customers,
    required super.orders,
    required super.gmv,
    required super.commission,
    required super.subscriptions,
  });

  factory AdminOverviewModel.fromJson(Map<String, dynamic> json) {
    return AdminOverviewModel(
      storesTotal: (json['stores_total'] as num).toInt(),
      storesActive: (json['stores_active'] as num).toInt(),
      storesPending: (json['stores_pending'] as num).toInt(),
      customers: (json['customers'] as num).toInt(),
      orders: (json['orders'] as num).toInt(),
      gmv: (json['gmv'] as num).toDouble(),
      commission: (json['commission'] as num).toDouble(),
      subscriptions: (json['subscriptions'] as num).toDouble(),
    );
  }
}
