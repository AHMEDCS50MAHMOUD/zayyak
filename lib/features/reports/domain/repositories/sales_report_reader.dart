import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/reports/domain/entities/sales_report.dart';

abstract interface class SalesReportReader {
  Future<Either<Failure, SalesReport>> getReport({
    required String storeId,
    required int days,
  });
}
