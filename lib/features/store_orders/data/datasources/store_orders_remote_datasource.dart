import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/store_orders/data/models/store_order_model.dart';

abstract interface class StoreOrdersRemoteDataSource {
  Future<List<StoreOrderModel>> getStoreOrders(String storeId);

  Future<List<StoreOrderModel>> getStoreOrdersPage(
    String storeId, {
    OrderStatus? status,
    required int offset,
    required int limit,
  });

  Future<void> setStatus({required String orderId, required String status});
}

class StoreOrdersRemoteDataSourceImpl implements StoreOrdersRemoteDataSource {
  const StoreOrdersRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  static const _orderColumns =
      'id,status,payment_method,payment_status,subtotal,discount,'
      'shipping_fee,total,commission_amount,created_at,shipping_name,'
      'shipping_phone,shipping_address,shipping_city,notes,'
      'order_items(product_name,size,color,unit_price,quantity)';

  @override
  Future<List<StoreOrderModel>> getStoreOrders(String storeId) async {
    final rows = await _client
        .from('orders')
        .select(_orderColumns)
        .eq('store_id', storeId)
        .order('created_at', ascending: false);
    return rows.map(StoreOrderModel.fromJson).toList();
  }

  @override
  Future<List<StoreOrderModel>> getStoreOrdersPage(
    String storeId, {
    OrderStatus? status,
    required int offset,
    required int limit,
  }) async {
    var query = _client
        .from('orders')
        .select(_orderColumns)
        .eq('store_id', storeId);
    if (status != null) query = query.eq('status', status.name);

    final rows = await query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(offset, offset + limit - 1);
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
