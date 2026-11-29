import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';
import 'package:zayyak/shared/dashboard/dashboard_range.dart';

abstract interface class StoreDashboardReader {
  Future<Either<Failure, StoreDashboard>> getDashboard(DashboardRange range);
}
