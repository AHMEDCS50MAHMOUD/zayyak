import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/admin/data/models/admin_dashboard_model.dart';
import 'package:zayyak/features/admin/domain/entities/dashboard_range.dart';

abstract interface class AdminDashboardRemoteDataSource {
  Future<AdminDashboardModel> getDashboard(DashboardRange range);
}

class AdminDashboardRemoteDataSourceImpl
    implements AdminDashboardRemoteDataSource {
  const AdminDashboardRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<AdminDashboardModel> getDashboard(DashboardRange range) async {
    final json = await _client.rpc<dynamic>(
      'admin_dashboard',
      params: {
        'p_from': range.from.toUtc().toIso8601String(),
        'p_to': range.to.toUtc().toIso8601String(),
      },
    );
    return AdminDashboardModel.fromJson(Map<String, dynamic>.from(json as Map));
  }
}
