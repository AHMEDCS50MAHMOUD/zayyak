import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:zayyak/features/subscriptions/data/repositories/subscriptions_repository_impl.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_info.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_payment.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/subscription_reader.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/subscription_writer.dart';
import 'package:zayyak/features/subscriptions/domain/usecases/get_active_plans.dart';
import 'package:zayyak/features/subscriptions/domain/usecases/get_my_subscription.dart';
import 'package:zayyak/features/subscriptions/domain/usecases/record_payment.dart';

final _subscriptionsRepositoryProvider =
    Provider<SubscriptionsRepositoryImpl>(
  (ref) => SubscriptionsRepositoryImpl(
    SubscriptionsRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final subscriptionReaderProvider = Provider<SubscriptionReader>(
  (ref) => ref.watch(_subscriptionsRepositoryProvider),
);

final subscriptionWriterProvider = Provider<SubscriptionWriter>(
  (ref) => ref.watch(_subscriptionsRepositoryProvider),
);

final getMySubscriptionUseCaseProvider = Provider<GetMySubscription>(
  (ref) => GetMySubscription(ref.watch(subscriptionReaderProvider)),
);

final getActivePlansUseCaseProvider = Provider<GetActivePlans>(
  (ref) => GetActivePlans(ref.watch(subscriptionReaderProvider)),
);

final recordPaymentUseCaseProvider = Provider<RecordPayment>(
  (ref) => RecordPayment(ref.watch(subscriptionWriterProvider)),
);

/// Store owner's own subscription.
final mySubscriptionProvider =
    FutureProvider.autoDispose<SubscriptionInfo?>((ref) async {
  final result =
      await ref.watch(getMySubscriptionUseCaseProvider)(const NoParams());
  return result.getOrThrow();
});

/// All active plans (for display/selection).
final activePlansProvider =
    FutureProvider.autoDispose<List<Plan>>((ref) async {
  final result =
      await ref.watch(getActivePlansUseCaseProvider)(const NoParams());
  return result.getOrThrow();
});

/// Store owner's payment history.
final myPaymentsProvider =
    FutureProvider.autoDispose<List<SubscriptionPayment>>((ref) async {
  final repo = ref.watch(subscriptionReaderProvider);
  final result = await repo.getMyPayments();
  return result.getOrThrow();
});

/// Admin: all stores' subscription statuses.
final allSubscriptionsProvider =
    FutureProvider.autoDispose<List<SubscriptionInfo>>((ref) async {
  final repo = ref.watch(subscriptionReaderProvider);
  final result = await repo.getAllSubscriptions();
  return result.getOrThrow();
});
