import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';

abstract interface class SubscriptionWriter {
  /// Admin: record a payment and extend the subscription.
  Future<Either<Failure, Unit>> recordPayment({
    required String storeId,
    required double amount,
    required int months,
  });

  /// Admin: change a store's plan.
  Future<Either<Failure, Unit>> changePlan({
    required String storeId,
    required String planId,
  });

  /// Admin: suspend all expired stores.
  Future<Either<Failure, int>> suspendExpiredStores();
}
