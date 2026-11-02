import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/admin/data/datasources/admin_remote_datasource.dart';
import 'package:zayyak/features/admin/data/repositories/admin_repository_impl.dart';
import 'package:zayyak/features/admin/domain/entities/admin_overview.dart';
import 'package:zayyak/features/admin/domain/entities/admin_store.dart';
import 'package:zayyak/features/admin/domain/entities/plan.dart';
import 'package:zayyak/features/admin/domain/repositories/platform_stats_repository.dart';
import 'package:zayyak/features/admin/domain/repositories/store_moderation_repository.dart';
import 'package:zayyak/features/admin/domain/usecases/approve_store.dart';
import 'package:zayyak/features/admin/domain/usecases/get_admin_overview.dart';
import 'package:zayyak/features/admin/domain/usecases/get_all_stores.dart';
import 'package:zayyak/features/admin/domain/usecases/get_plans.dart';
import 'package:zayyak/features/admin/domain/usecases/set_store_status.dart';

final _adminRepositoryProvider = Provider<AdminRepositoryImpl>(
  (ref) => AdminRepositoryImpl(
    AdminRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

// The same implementation is exposed through two narrow interfaces (ISP).
final platformStatsRepositoryProvider = Provider<PlatformStatsRepository>(
  (ref) => ref.watch(_adminRepositoryProvider),
);

final storeModerationRepositoryProvider = Provider<StoreModerationRepository>(
  (ref) => ref.watch(_adminRepositoryProvider),
);

final getAdminOverviewUseCaseProvider = Provider<GetAdminOverview>(
  (ref) => GetAdminOverview(ref.watch(platformStatsRepositoryProvider)),
);

final getAllStoresUseCaseProvider = Provider<GetAllStores>(
  (ref) => GetAllStores(ref.watch(storeModerationRepositoryProvider)),
);

final getPlansUseCaseProvider = Provider<GetPlans>(
  (ref) => GetPlans(ref.watch(storeModerationRepositoryProvider)),
);

final approveStoreUseCaseProvider = Provider<ApproveStore>(
  (ref) => ApproveStore(ref.watch(storeModerationRepositoryProvider)),
);

final setStoreStatusUseCaseProvider = Provider<SetStoreStatus>(
  (ref) => SetStoreStatus(ref.watch(storeModerationRepositoryProvider)),
);

final adminOverviewProvider = FutureProvider.autoDispose<AdminOverview>(
  (ref) async {
    final result =
        await ref.watch(getAdminOverviewUseCaseProvider)(const NoParams());
    return result.getOrThrow();
  },
);

final adminStoresProvider = FutureProvider.autoDispose<List<AdminStore>>(
  (ref) async {
    final result =
        await ref.watch(getAllStoresUseCaseProvider)(const NoParams());
    return result.getOrThrow();
  },
);

final plansProvider = FutureProvider.autoDispose<List<Plan>>((ref) async {
  final result = await ref.watch(getPlansUseCaseProvider)(const NoParams());
  return result.getOrThrow();
});
