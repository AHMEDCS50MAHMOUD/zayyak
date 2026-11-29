import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/features/store_dashboard/data/datasources/store_dashboard_remote_datasource.dart';
import 'package:zayyak/features/store_dashboard/data/repositories/store_dashboard_repository_impl.dart';
import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';
import 'package:zayyak/features/store_dashboard/domain/repositories/store_dashboard_reader.dart';
import 'package:zayyak/features/store_dashboard/domain/usecases/get_store_dashboard.dart';
import 'package:zayyak/shared/dashboard/dashboard_range.dart';

final storeDashboardReaderProvider = Provider<StoreDashboardReader>(
  (ref) => StoreDashboardRepositoryImpl(
    StoreDashboardRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final getStoreDashboardUseCaseProvider = Provider<GetStoreDashboard>(
  (ref) => GetStoreDashboard(ref.watch(storeDashboardReaderProvider)),
);

/// The period selected on the store dashboard (last 30 days by default).
class StoreDashboardRangeController extends Notifier<DashboardRange> {
  @override
  DashboardRange build() => DashboardRange.lastDays(30);

  void select(DashboardRange range) => state = range;
}

final storeDashboardRangeProvider =
    NotifierProvider<StoreDashboardRangeController, DashboardRange>(
  StoreDashboardRangeController.new,
);

final storeDashboardProvider = FutureProvider.autoDispose<StoreDashboard>(
  (ref) async {
    final range = ref.watch(storeDashboardRangeProvider);
    final result = await ref.watch(getStoreDashboardUseCaseProvider)(range);
    return result.getOrThrow();
  },
);
