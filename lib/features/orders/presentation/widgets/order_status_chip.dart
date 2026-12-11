import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';

extension OrderStatusUi on OrderStatus {
  String get label => switch (this) {
        OrderStatus.pending   => 'قيد المراجعة',
        OrderStatus.confirmed => 'تم التأكيد',
        OrderStatus.shipped   => 'تم الشحن',
        OrderStatus.delivered => 'تم التسليم',
        OrderStatus.cancelled => 'ملغي',
      };

  Color get statusColor => switch (this) {
        OrderStatus.pending   => const Color(0xFFD4874A),
        OrderStatus.confirmed => const Color(0xFF4A6C8C),
        OrderStatus.shipped   => const Color(0xFF7A5C8C),
        OrderStatus.delivered => const Color(0xFF4A7C59),
        OrderStatus.cancelled => const Color(0xFFC0392B),
      };
}

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({required this.status, super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.statusColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
