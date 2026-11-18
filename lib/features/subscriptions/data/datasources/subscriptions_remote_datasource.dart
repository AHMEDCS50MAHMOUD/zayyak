import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/subscriptions/data/models/plan_model.dart';
import 'package:zayyak/features/subscriptions/data/models/subscription_info_model.dart';
import 'package:zayyak/features/subscriptions/data/models/subscription_payment_model.dart';

abstract interface class SubscriptionsRemoteDataSource {
  Future<SubscriptionInfoModel?> getMySubscription();
  Future<List<PlanModel>> getActivePlans();
  Future<List<SubscriptionPaymentModel>> getMyPayments();
  Future<List<SubscriptionInfoModel>> getAllSubscriptions();
  Future<void> recordPayment({
    required String storeId,
    required double amount,
    required int months,
  });
  Future<void> changePlan({required String storeId, required String planId});
  Future<int> suspendExpiredStores();
}

class SubscriptionsRemoteDataSourceImpl
    implements SubscriptionsRemoteDataSource {
  const SubscriptionsRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<SubscriptionInfoModel?> getMySubscription() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;

    // Get my store id first
    final store = await _client
        .from('stores')
        .select('id')
        .eq('owner_id', uid)
        .maybeSingle();
    if (store == null) return null;

    final row = await _client
        .from('subscription_status')
        .select()
        .eq('store_id', store['id'] as String)
        .maybeSingle();
    if (row == null) return null;
    return SubscriptionInfoModel.fromJson(row);
  }

  @override
  Future<List<PlanModel>> getActivePlans() async {
    final rows = await _client
        .from('plans')
        .select()
        .eq('is_active', true)
        .order('sort_order');
    return rows.map(PlanModel.fromJson).toList();
  }

  @override
  Future<List<SubscriptionPaymentModel>> getMyPayments() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return const [];
    final store = await _client
        .from('stores')
        .select('id')
        .eq('owner_id', uid)
        .maybeSingle();
    if (store == null) return const [];
    final rows = await _client
        .from('subscription_payments')
        .select()
        .eq('store_id', store['id'] as String)
        .order('paid_at', ascending: false);
    return rows.map(SubscriptionPaymentModel.fromJson).toList();
  }

  @override
  Future<List<SubscriptionInfoModel>> getAllSubscriptions() async {
    final rows = await _client
        .from('subscription_status')
        .select()
        .order('days_remaining');
    return rows.map(SubscriptionInfoModel.fromJson).toList();
  }

  @override
  Future<void> recordPayment({
    required String storeId,
    required double amount,
    required int months,
  }) async {
    await _client.rpc<dynamic>(
      'record_subscription_payment',
      params: {'p_store': storeId, 'p_amount': amount, 'p_months': months},
    );
  }

  @override
  Future<void> changePlan({
    required String storeId,
    required String planId,
  }) async {
    await _client.rpc<dynamic>(
      'change_store_plan',
      params: {'p_store': storeId, 'p_plan': planId},
    );
  }

  @override
  Future<int> suspendExpiredStores() async {
    final result = await _client.rpc<dynamic>('suspend_expired_stores');
    return (result as num?)?.toInt() ?? 0;
  }
}
