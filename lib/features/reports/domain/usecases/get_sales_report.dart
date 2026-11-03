import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/reports/domain/entities/sales_report.dart';
import 'package:zayyak/features/reports/domain/repositories/sales_report_reader.dart';

class GetSalesReport implements UseCase<SalesReport, GetSalesReportParams> {
  const GetSalesReport(this._reader);
  final SalesReportReader _reader;

  @override
  Future<Either<Failure, SalesReport>> call(GetSalesReportParams params) =>
      _reader.getReport(storeId: params.storeId, days: params.days);
}

class GetSalesReportParams extends Equatable {
  const GetSalesReportParams({required this.storeId, required this.days});
  final String storeId;
  final int days;

  @override
  List<Object?> get props => [storeId, days];
}
