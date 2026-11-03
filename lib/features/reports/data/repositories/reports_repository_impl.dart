import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/reports/data/datasources/reports_remote_datasource.dart';
import 'package:zayyak/features/reports/domain/entities/sales_report.dart';
import 'package:zayyak/features/reports/domain/repositories/sales_report_reader.dart';

class ReportsRepositoryImpl implements SalesReportReader {
  const ReportsRepositoryImpl(this._remote);
  final ReportsRemoteDataSource _remote;

  @override
  Future<Either<Failure, SalesReport>> getReport({
    required String storeId,
    required int days,
  }) =>
      guardCall<SalesReport>(
        () => _remote.getReport(storeId: storeId, days: days),
      );
}
