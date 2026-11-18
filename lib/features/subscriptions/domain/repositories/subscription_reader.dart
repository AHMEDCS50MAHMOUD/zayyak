import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_info.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_payment.dart';

abstract interface class SubscriptionReader {
  Future<Either<Failure, SubscriptionInfo?>> getMySubscription();

  Future<Either<Failure, List<Plan>>> getActivePlans();

  Future<Either<Failure, List<SubscriptionPayment>>> getMyPayments();

  /// Admin: all stores' subscription statuses.
  Future<Either<Failure, List<SubscriptionInfo>>> getAllSubscriptions();
}
