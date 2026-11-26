import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/features/admin/data/datasources/admin_dashboard_remote_datasource.dart';
import 'package:zayyak/features/admin/data/repositories/admin_dashboard_repository_impl.dart';
import 'package:zayyak/features/admin/domain/entities/admin_dashboard.dart';
import 'package:zayyak/features/admin/domain/entities/dashboard_range.dart';
import 'package:zayyak/features/admin/domain/repositories/admin_dashboard_reader.dart';
import 'package:zayyak/features/admin/domain/usecases/get_admin_dashboard.dart';

final adminDashboardReaderProvider = Provider<AdminDashboardReader>(
  (ref) => AdminDashboardRepositoryImpl(
    AdminDashboardRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final getAdminDashboardUseCaseProvider = Provider<GetAdminDashboard>(
  (ref) => GetAdminDashboard(ref.watch(adminDashboardReaderProvider)),
);

/// The period selected on the dashboard (last 30 days by default).
class DashboardRangeController extends Notifier<DashboardRange> {
  @override
  DashboardRange build() => DashboardRange.lastDays(30);

  void select(DashboardRange range) => state = range;
}

final dashboardRangeProvider =
    NotifierProvider<DashboardRangeController, DashboardRange>(
  DashboardRangeController.new,
);

final adminDashboardProvider = FutureProvider.autoDispose<AdminDashboard>(
  (ref) async {
    final range = ref.watch(dashboardRangeProvider);
    final result = await ref.watch(getAdminDashboardUseCaseProvider)(range);
    return result.getOrThrow();
  },
);
