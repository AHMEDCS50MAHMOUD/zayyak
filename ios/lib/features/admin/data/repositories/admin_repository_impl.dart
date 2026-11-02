import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/admin/data/datasources/admin_remote_datasource.dart';
import 'package:zayyak/features/admin/domain/entities/admin_overview.dart';
import 'package:zayyak/features/admin/domain/entities/admin_store.dart';
import 'package:zayyak/features/admin/domain/entities/plan.dart';
import 'package:zayyak/features/admin/domain/repositories/platform_stats_repository.dart';
import 'package:zayyak/features/admin/domain/repositories/store_moderation_repository.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

class AdminRepositoryImpl
    implements PlatformStatsRepository, StoreModerationRepository {
  const AdminRepositoryImpl(this._remote);
  final AdminRemoteDataSource _remote;

  @override
  Future<Either<Failure, AdminOverview>> getOverview() =>
      guardCall<AdminOverview>(_remote.getOverview);

  @override
  Future<Either<Failure, List<AdminStore>>> getStores() =>
      guardCall<List<AdminStore>>(_remote.getStores);

  @override
  Future<Either<Failure, List<Plan>>> getPlans() =>
      guardCall<List<Plan>>(_remote.getPlans);

  @override
  Future<Either<Failure, Unit>> approveStore({
    required String storeId,
    required String planId,
  }) =>
      guardCall(() async {
        await _remote.approveStore(storeId: storeId, planId: planId);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setStoreStatus({
    required String storeId,
    required StoreStatus status,
  }) =>
      guardCall(() async {
        await _remote.setStoreStatus(storeId: storeId, status: status.name);
        return unit;
      });
}
