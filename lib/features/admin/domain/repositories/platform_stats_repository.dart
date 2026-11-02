import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/admin/domain/entities/admin_overview.dart';

abstract interface class PlatformStatsRepository {
  Future<Either<Failure, AdminOverview>> getOverview();
}
