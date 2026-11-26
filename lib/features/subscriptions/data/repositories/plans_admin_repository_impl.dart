import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/subscriptions/data/datasources/plans_admin_remote_datasource.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan_draft.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/plans_admin_repository.dart';

class PlansAdminRepositoryImpl implements PlansAdminRepository {
  const PlansAdminRepositoryImpl(this._remote);
  final PlansAdminRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Plan>>> getAllPlans() =>
      guardCall<List<Plan>>(_remote.getAllPlans);

  @override
  Future<Either<Failure, Unit>> savePlan(PlanDraft draft) =>
      guardCall(() async {
        await _remote.savePlan(draft);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setPlanActive({
    required String planId,
    required bool isActive,
  }) =>
      guardCall(() async {
        await _remote.setPlanActive(planId: planId, isActive: isActive);
        return unit;
      });
}
