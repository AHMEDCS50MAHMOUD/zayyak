import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/store_dashboard/data/models/store_dashboard_model.dart';
import 'package:zayyak/shared/dashboard/dashboard_range.dart';

abstract interface class StoreDashboardRemoteDataSource {
  Future<StoreDashboardModel> getDashboard(DashboardRange range);
}

/// The RPC works on the caller's own store, so no store id is sent.
class StoreDashboardRemoteDataSourceImpl
    implements StoreDashboardRemoteDataSource {
  const StoreDashboardRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<StoreDashboardModel> getDashboard(DashboardRange range) async {
    final json = await _client.rpc<dynamic>(
      'store_dashboard',
      params: {
        'p_from': range.from.toUtc().toIso8601String(),
        'p_to': range.to.toUtc().toIso8601String(),
      },
    );
    return StoreDashboardModel.fromJson(Map<String, dynamic>.from(json as Map));
  }
}
