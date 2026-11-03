import 'package:zayyak/features/reports/domain/entities/daily_sales.dart';
import 'package:zayyak/features/reports/domain/entities/sales_report.dart';
import 'package:zayyak/features/reports/domain/entities/top_product.dart';

class SalesReportModel extends SalesReport {
  const SalesReportModel({required super.daily, required super.topProducts});

  /// [dailyRows] come from the `daily_sales` view, [topRows] from `top_products`.
  factory SalesReportModel.fromRows({
    required List<Map<String, dynamic>> dailyRows,
    required List<Map<String, dynamic>> topRows,
  }) {
    return SalesReportModel(
      daily: [
        for (final r in dailyRows)
          DailySales(
            day: DateTime.parse(r['day'] as String),
            ordersCount: (r['orders_count'] as num).toInt(),
            revenue: (r['revenue'] as num).toDouble(),
            commission: (r['commission'] as num).toDouble(),
          ),
      ],
      topProducts: [
        for (final r in topRows)
          TopProduct(
            name: r['product_name'] as String,
            unitsSold: (r['units_sold'] as num).toInt(),
            revenue: (r['revenue'] as num).toDouble(),
          ),
      ],
    );
  }
}
