import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/reviews/domain/entities/review_eligibility.dart';
import 'package:zayyak/features/reviews/domain/repositories/reviews_repository.dart';

class GetMyEligibility
    implements UseCase<List<ReviewEligibility>, NoParams> {
  const GetMyEligibility(this._repository);
  final ReviewsRepository _repository;

  @override
  Future<Either<Failure, List<ReviewEligibility>>> call(NoParams params) =>
      _repository.getMyEligibility();
}
