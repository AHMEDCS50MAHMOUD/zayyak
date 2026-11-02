import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/admin/domain/entities/admin_overview.dart';
import 'package:zayyak/features/admin/domain/repositories/platform_stats_repository.dart';

class GetAdminOverview implements UseCase<AdminOverview, NoParams> {
  const GetAdminOverview(this._repository);
  final PlatformStatsRepository _repository;

  @override
  Future<Either<Failure, AdminOverview>> call(NoParams params) =>
      _repository.getOverview();
}
