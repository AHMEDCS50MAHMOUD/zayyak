import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/admin/domain/entities/plan.dart';
import 'package:zayyak/features/admin/domain/repositories/store_moderation_repository.dart';

class GetPlans implements UseCase<List<Plan>, NoParams> {
  const GetPlans(this._repository);
  final StoreModerationRepository _repository;

  @override
  Future<Either<Failure, List<Plan>>> call(NoParams params) =>
      _repository.getPlans();
}
