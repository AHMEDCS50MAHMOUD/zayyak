import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/store_dashboard/data/datasources/store_dashboard_remote_datasource.dart';
import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';
import 'package:zayyak/features/store_dashboard/domain/repositories/store_dashboard_reader.dart';
import 'package:zayyak/shared/dashboard/dashboard_range.dart';

class StoreDashboardRepositoryImpl implements StoreDashboardReader {
  const StoreDashboardRepositoryImpl(this._remote);
  final StoreDashboardRemoteDataSource _remote;

  @override
  Future<Either<Failure, StoreDashboard>> getDashboard(DashboardRange range) =>
      guardCall<StoreDashboard>(() => _remote.getDashboard(range));
}
