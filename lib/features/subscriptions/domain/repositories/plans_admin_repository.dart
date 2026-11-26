import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan_draft.dart';

/// Admin-only management of subscription plans.
/// Plans are never deleted (subscriptions reference them): only deactivated.
abstract interface class PlansAdminRepository {
  /// Every plan, active or not.
  Future<Either<Failure, List<Plan>>> getAllPlans();

  Future<Either<Failure, Unit>> savePlan(PlanDraft draft);

  Future<Either<Failure, Unit>> setPlanActive({
    required String planId,
    required bool isActive,
  });
}
