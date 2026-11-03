import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/reports/data/models/sales_report_model.dart';

abstract interface class ReportsRemoteDataSource {
  Future<SalesReportModel> getReport({
    required String storeId,
    required int days,
  });
}

/// Reads the `daily_sales` and `top_products` views. They run with the
/// caller's permissions, so an owner only ever sees their own store.
class ReportsRemoteDataSourceImpl implements ReportsRemoteDataSource {
  const ReportsRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<SalesReportModel> getReport({
    required String storeId,
    required int days,
  }) async {
    final since = DateTime.now().subtract(Duration(days: days));
    final sinceDate = since.toIso8601String().substring(0, 10);

    final dailyRows = await _client
        .from('daily_sales')
        .select()
        .eq('store_id', storeId)
        .gte('day', sinceDate)
        .order('day');

    final topRows = await _client
        .from('top_products')
        .select()
        .eq('store_id', storeId)
        .order('units_sold', ascending: false)
        .limit(5);

    return SalesReportModel.fromRows(dailyRows: dailyRows, topRows: topRows);
  }
}
