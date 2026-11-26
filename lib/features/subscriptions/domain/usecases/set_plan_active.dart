import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/plans_admin_repository.dart';

class SetPlanActive implements UseCase<Unit, SetPlanActiveParams> {
  const SetPlanActive(this._repository);
  final PlansAdminRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SetPlanActiveParams params) =>
      _repository.setPlanActive(
        planId: params.planId,
        isActive: params.isActive,
      );
}

class SetPlanActiveParams extends Equatable {
  const SetPlanActiveParams({required this.planId, required this.isActive});
  final String planId;
  final bool isActive;

  @override
  List<Object?> get props => [planId, isActive];
}
