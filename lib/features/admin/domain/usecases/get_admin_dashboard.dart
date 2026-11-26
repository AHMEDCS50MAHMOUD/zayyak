import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/admin/domain/entities/admin_dashboard.dart';
import 'package:zayyak/features/admin/domain/entities/dashboard_range.dart';
import 'package:zayyak/features/admin/domain/repositories/admin_dashboard_reader.dart';

class GetAdminDashboard implements UseCase<AdminDashboard, DashboardRange> {
  const GetAdminDashboard(this._reader);
  final AdminDashboardReader _reader;

  @override
  Future<Either<Failure, AdminDashboard>> call(DashboardRange range) =>
      _reader.getDashboard(range);
}
