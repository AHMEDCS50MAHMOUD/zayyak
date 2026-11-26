import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/admin/presentation/providers/admin_providers.dart';
import 'package:zayyak/features/subscriptions/data/datasources/plans_admin_remote_datasource.dart';
import 'package:zayyak/features/subscriptions/data/repositories/plans_admin_repository_impl.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/plans_admin_repository.dart';
import 'package:zayyak/features/subscriptions/domain/usecases/get_all_plans.dart';
import 'package:zayyak/features/subscriptions/domain/usecases/save_plan.dart';
import 'package:zayyak/features/subscriptions/domain/usecases/set_plan_active.dart';
import 'package:zayyak/features/subscriptions/presentation/providers/subscriptions_providers.dart';

final plansAdminRepositoryProvider = Provider<PlansAdminRepository>(
  (ref) => PlansAdminRepositoryImpl(
    PlansAdminRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final getAllPlansUseCaseProvider = Provider<GetAllPlans>(
  (ref) => GetAllPlans(ref.watch(plansAdminRepositoryProvider)),
);

final savePlanUseCaseProvider = Provider<SavePlan>(
  (ref) => SavePlan(ref.watch(plansAdminRepositoryProvider)),
);

final setPlanActiveUseCaseProvider = Provider<SetPlanActive>(
  (ref) => SetPlanActive(ref.watch(plansAdminRepositoryProvider)),
);

/// Every plan (admin view, inactive ones included).
final adminAllPlansProvider = FutureProvider.autoDispose<List<Plan>>(
  (ref) async {
    final result = await ref.watch(getAllPlansUseCaseProvider)(const NoParams());
    return result.getOrThrow();
  },
);

/// Call after any plan change so every list that shows plans refreshes
/// (this screen, the "approve store" plan picker and the active-plans list).
void refreshPlanLists(WidgetRef ref) {
  ref
    ..invalidate(adminAllPlansProvider)
    ..invalidate(plansProvider)
    ..invalidate(activePlansProvider);
}
