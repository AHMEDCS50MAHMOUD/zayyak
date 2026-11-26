import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/subscriptions/data/models/plan_model.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan_draft.dart';

abstract interface class PlansAdminRemoteDataSource {
  Future<List<PlanModel>> getAllPlans();
  Future<void> savePlan(PlanDraft draft);
  Future<void> setPlanActive({required String planId, required bool isActive});
}

/// Talks to the `plans` table directly: the `plans_admin` policy only lets an
/// admin write, and the table's CHECK constraints validate price and percent.
class PlansAdminRemoteDataSourceImpl implements PlansAdminRemoteDataSource {
  const PlansAdminRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<List<PlanModel>> getAllPlans() async {
    final rows = await _client
        .from('plans')
        .select()
        .order('sort_order')
        .order('monthly_price');
    return rows.map(PlanModel.fromJson).toList();
  }

  @override
  Future<void> savePlan(PlanDraft draft) async {
    final values = {
      'name': draft.name,
      'monthly_price': draft.monthlyPrice,
      'commission_percent': draft.commissionPercent,
      'description': draft.description,
      'sort_order': draft.sortOrder,
      'is_active': draft.isActive,
    };
    final id = draft.id;
    if (id == null) {
      await _client.from('plans').insert(values);
    } else {
      await _client.from('plans').update(values).eq('id', id);
    }
  }

  @override
  Future<void> setPlanActive({
    required String planId,
    required bool isActive,
  }) async {
    await _client.from('plans').update({'is_active': isActive}).eq('id', planId);
  }
}
