import 'package:zayyak/features/orders/domain/entities/order_status.dart';

/// The allowed life of an order: pending -> confirmed -> shipped -> delivered.
extension OrderStatusFlow on OrderStatus {
  OrderStatus? get next => switch (this) {
        OrderStatus.pending => OrderStatus.confirmed,
        OrderStatus.confirmed => OrderStatus.shipped,
        OrderStatus.shipped => OrderStatus.delivered,
        _ => null,
      };

  bool get isCancellableByStore =>
      this == OrderStatus.pending ||
      this == OrderStatus.confirmed ||
      this == OrderStatus.shipped;
}
