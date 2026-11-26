import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/admin/data/datasources/admin_dashboard_remote_datasource.dart';
import 'package:zayyak/features/admin/domain/entities/admin_dashboard.dart';
import 'package:zayyak/features/admin/domain/entities/dashboard_range.dart';
import 'package:zayyak/features/admin/domain/repositories/admin_dashboard_reader.dart';

class AdminDashboardRepositoryImpl implements AdminDashboardReader {
  const AdminDashboardRepositoryImpl(this._remote);
  final AdminDashboardRemoteDataSource _remote;

  @override
  Future<Either<Failure, AdminDashboard>> getDashboard(DashboardRange range) =>
      guardCall<AdminDashboard>(() => _remote.getDashboard(range));
}
