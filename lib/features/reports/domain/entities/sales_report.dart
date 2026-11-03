import 'package:equatable/equatable.dart';
import 'package:zayyak/features/reports/domain/entities/daily_sales.dart';
import 'package:zayyak/features/reports/domain/entities/top_product.dart';

class SalesReport extends Equatable {
  const SalesReport({required this.daily, required this.topProducts});

  final List<DailySales> daily;
  final List<TopProduct> topProducts;

  int get totalOrders => daily.fold(0, (sum, d) => sum + d.ordersCount);

  /// Includes shipping fees.
  double get totalRevenue => daily.fold(0, (sum, d) => sum + d.revenue);

  double get totalCommission => daily.fold(0, (sum, d) => sum + d.commission);

  /// What stays with the store after the platform commission.
  double get netRevenue => totalRevenue - totalCommission;

  /// One entry per calendar day, oldest first; days without sales are zero.
  List<DailySales> lastDays(DateTime today, int days) {
    final end = DateTime(today.year, today.month, today.day);
    return [
      for (var i = days - 1; i >= 0; i--)
        _forDay(DateTime(end.year, end.month, end.day - i)),
    ];
  }

  DailySales _forDay(DateTime date) {
    for (final d in daily) {
      if (d.day.year == date.year &&
          d.day.month == date.month &&
          d.day.day == date.day) {
        return d;
      }
    }
    return DailySales(day: date, ordersCount: 0, revenue: 0, commission: 0);
  }

  @override
  List<Object?> get props => [daily, topProducts];
}
