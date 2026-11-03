import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/store_orders/data/models/store_order_model.dart';

abstract interface class StoreOrdersRemoteDataSource {
  Future<List<StoreOrderModel>> getStoreOrders(String storeId);

  Future<void> setStatus({required String orderId, required String status});
}

class StoreOrdersRemoteDataSourceImpl implements StoreOrdersRemoteDataSource {
  const StoreOrdersRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<List<StoreOrderModel>> getStoreOrders(String storeId) async {
    final rows = await _client
        .from('orders')
        .select('*, order_items(*)')
        .eq('store_id', storeId)
        .order('created_at', ascending: false);
    return rows.map(StoreOrderModel.fromJson).toList();
  }

  @override
  Future<void> setStatus({
    required String orderId,
    required String status,
  }) async {
    await _client.rpc<dynamic>(
      'set_order_status',
      params: {'p_order': orderId, 'p_status': status},
    );
  }
}
