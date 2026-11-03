import 'package:flutter/material.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';

extension OrderStatusUi on OrderStatus {
  String get label => switch (this) {
        OrderStatus.pending => 'قيد المراجعة',
        OrderStatus.confirmed => 'تم التأكيد',
        OrderStatus.shipped => 'تم الشحن',
        OrderStatus.delivered => 'تم التسليم',
        OrderStatus.cancelled => 'ملغي',
      };

  Color get color => switch (this) {
        OrderStatus.pending => Colors.orange,
        OrderStatus.confirmed => Colors.blue,
        OrderStatus.shipped => Colors.indigo,
        OrderStatus.delivered => Colors.green,
        OrderStatus.cancelled => Colors.red,
      };
}

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({required this.status, super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Chip(
      label: Text(status.label),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
      backgroundColor: color.withValues(alpha: 0.12),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}
