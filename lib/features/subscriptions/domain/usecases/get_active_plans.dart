import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/subscription_reader.dart';

class GetActivePlans implements UseCase<List<Plan>, NoParams> {
  const GetActivePlans(this._reader);
  final SubscriptionReader _reader;

  @override
  Future<Either<Failure, List<Plan>>> call(NoParams params) =>
      _reader.getActivePlans();
}
