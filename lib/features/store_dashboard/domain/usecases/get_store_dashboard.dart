import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';
import 'package:zayyak/features/store_dashboard/domain/repositories/store_dashboard_reader.dart';
import 'package:zayyak/shared/dashboard/dashboard_range.dart';

class GetStoreDashboard implements UseCase<StoreDashboard, DashboardRange> {
  const GetStoreDashboard(this._reader);
  final StoreDashboardReader _reader;

  @override
  Future<Either<Failure, StoreDashboard>> call(DashboardRange range) =>
      _reader.getDashboard(range);
}
