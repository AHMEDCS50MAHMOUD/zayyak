import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/admin/domain/entities/admin_dashboard.dart';
import 'package:zayyak/features/admin/domain/entities/dashboard_range.dart';

abstract interface class AdminDashboardReader {
  Future<Either<Failure, AdminDashboard>> getDashboard(DashboardRange range);
}
