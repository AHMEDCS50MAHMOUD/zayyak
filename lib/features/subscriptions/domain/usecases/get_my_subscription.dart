import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_info.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/subscription_reader.dart';

class GetMySubscription implements UseCase<SubscriptionInfo?, NoParams> {
  const GetMySubscription(this._reader);
  final SubscriptionReader _reader;

  @override
  Future<Either<Failure, SubscriptionInfo?>> call(NoParams params) =>
      _reader.getMySubscription();
}
