import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/admin/data/models/admin_overview_model.dart';
import 'package:zayyak/features/admin/data/models/admin_store_model.dart';
import 'package:zayyak/features/admin/data/models/plan_model.dart';

abstract interface class AdminRemoteDataSource {
  Future<AdminOverviewModel> getOverview();

  Future<List<AdminStoreModel>> getStores();

  Future<List<PlanModel>> getPlans();

  Future<void> approveStore({required String storeId, required String planId});

  Future<void> setStoreStatus({
    required String storeId,
    required String status,
  });
}

class AdminRemoteDataSourceImpl implements AdminRemoteDataSource {
  const AdminRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<AdminOverviewModel> getOverview() async {
    final result = await _client.rpc<dynamic>('admin_overview');
    return AdminOverviewModel.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }

  @override
  Future<List<AdminStoreModel>> getStores() async {
    final rows = await _client
        .from('stores')
        .select('*, profiles(full_name, phone)')
        .order('created_at', ascending: false);
    return rows.map(AdminStoreModel.fromJson).toList();
  }

  @override
  Future<List<PlanModel>> getPlans() async {
    final rows = await _client
        .from('plans')
        .select()
        .eq('is_active', true)
        .order('monthly_price');
    return rows.map(PlanModel.fromJson).toList();
  }

  @override
  Future<void> approveStore({
    required String storeId,
    required String planId,
  }) async {
    await _client.rpc<dynamic>(
      'approve_store',
      params: {'p_store': storeId, 'p_plan': planId},
    );
  }

  @override
  Future<void> setStoreStatus({
    required String storeId,
    required String status,
  }) async {
    await _client.rpc<dynamic>(
      'set_store_status',
      params: {'p_store': storeId, 'p_status': status},
    );
  }
}
