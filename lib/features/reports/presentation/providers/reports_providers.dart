import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/features/reports/data/datasources/reports_remote_datasource.dart';
import 'package:zayyak/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:zayyak/features/reports/domain/entities/sales_report.dart';
import 'package:zayyak/features/reports/domain/repositories/sales_report_reader.dart';
import 'package:zayyak/features/reports/domain/usecases/get_sales_report.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

final salesReportReaderProvider = Provider<SalesReportReader>(
  (ref) => ReportsRepositoryImpl(
    ReportsRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final getSalesReportUseCaseProvider = Provider<GetSalesReport>(
  (ref) => GetSalesReport(ref.watch(salesReportReaderProvider)),
);

/// Sales report of the signed-in owner's store for the last [days] days.
final salesReportProvider =
    FutureProvider.autoDispose.family<SalesReport, int>((ref, days) async {
  final store = ref.watch(myStoreProvider).value;
  if (store == null) return const SalesReport(daily: [], topProducts: []);
  final result = await ref.watch(getSalesReportUseCaseProvider)(
    GetSalesReportParams(storeId: store.id, days: days),
  );
  return result.getOrThrow();
});
