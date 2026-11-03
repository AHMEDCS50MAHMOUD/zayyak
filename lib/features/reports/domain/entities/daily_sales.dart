import 'package:equatable/equatable.dart';

class DailySales extends Equatable {
  const DailySales({
    required this.day,
    required this.ordersCount,
    required this.revenue,
    required this.commission,
  });

  final DateTime day;
  final int ordersCount;
  final double revenue;
  final double commission;

  @override
  List<Object?> get props => [day, ordersCount, revenue, commission];
}
