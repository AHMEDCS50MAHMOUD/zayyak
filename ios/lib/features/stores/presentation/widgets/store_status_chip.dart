import 'package:flutter/material.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

extension StoreStatusUi on StoreStatus {
  String get label => switch (this) {
        StoreStatus.pending => 'قيد المراجعة',
        StoreStatus.active => 'نشط',
        StoreStatus.suspended => 'موقوف',
        StoreStatus.rejected => 'مرفوض',
      };

  Color get color => switch (this) {
        StoreStatus.pending => Colors.orange,
        StoreStatus.active => Colors.green,
        StoreStatus.suspended => Colors.blueGrey,
        StoreStatus.rejected => Colors.red,
      };
}

class StoreStatusChip extends StatelessWidget {
  const StoreStatusChip({required this.status, super.key});

  final StoreStatus status;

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
