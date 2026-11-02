import 'package:equatable/equatable.dart';

class AdminOverview extends Equatable {
  const AdminOverview({
    required this.storesTotal,
    required this.storesActive,
    required this.storesPending,
    required this.customers,
    required this.orders,
    required this.gmv,
    required this.commission,
    required this.subscriptions,
  });

  final int storesTotal;
  final int storesActive;
  final int storesPending;
  final int customers;
  final int orders;
  final double gmv;
  final double commission;
  final double subscriptions;

  /// What the platform actually earns: commissions + subscription payments.
  double get platformRevenue => commission + subscriptions;

  @override
  List<Object?> get props => [
        storesTotal,
        storesActive,
        storesPending,
        customers,
        orders,
        gmv,
        commission,
        subscriptions,
      ];
}
