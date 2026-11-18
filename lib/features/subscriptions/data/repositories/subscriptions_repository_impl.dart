import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_info.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_payment.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/subscription_reader.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/subscription_writer.dart';

class SubscriptionsRepositoryImpl
    implements SubscriptionReader, SubscriptionWriter {
  const SubscriptionsRepositoryImpl(this._remote);
  final SubscriptionsRemoteDataSource _remote;

  @override
  Future<Either<Failure, SubscriptionInfo?>> getMySubscription() =>
      guardCall(_remote.getMySubscription);

  @override
  Future<Either<Failure, List<Plan>>> getActivePlans() =>
      guardCall<List<Plan>>(_remote.getActivePlans);

  @override
  Future<Either<Failure, List<SubscriptionPayment>>> getMyPayments() =>
      guardCall<List<SubscriptionPayment>>(_remote.getMyPayments);

  @override
  Future<Either<Failure, List<SubscriptionInfo>>> getAllSubscriptions() =>
      guardCall<List<SubscriptionInfo>>(_remote.getAllSubscriptions);

  @override
  Future<Either<Failure, Unit>> recordPayment({
    required String storeId,
    required double amount,
    required int months,
  }) =>
      guardCall(() async {
        await _remote.recordPayment(
          storeId: storeId,
          amount: amount,
          months: months,
        );
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> changePlan({
    required String storeId,
    required String planId,
  }) =>
      guardCall(() async {
        await _remote.changePlan(storeId: storeId, planId: planId);
        return unit;
      });

  @override
  Future<Either<Failure, int>> suspendExpiredStores() =>
      guardCall(_remote.suspendExpiredStores);
}
