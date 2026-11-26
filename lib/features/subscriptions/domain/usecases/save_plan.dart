import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan_draft.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/plans_admin_repository.dart';

class SavePlan implements UseCase<Unit, PlanDraft> {
  const SavePlan(this._repository);
  final PlansAdminRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(PlanDraft draft) =>
      _repository.savePlan(draft);
}
