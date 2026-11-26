import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/plans_admin_repository.dart';

class GetAllPlans implements UseCase<List<Plan>, NoParams> {
  const GetAllPlans(this._repository);
  final PlansAdminRepository _repository;

  @override
  Future<Either<Failure, List<Plan>>> call(NoParams params) =>
      _repository.getAllPlans();
}
