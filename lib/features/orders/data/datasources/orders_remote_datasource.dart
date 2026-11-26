import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/orders/data/models/customer_order_model.dart';
import 'package:zayyak/features/orders/domain/entities/order_line_request.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';

abstract interface class OrdersRemoteDataSource {
  Future<String> placeOrder({
    required List<OrderLineRequest> items,
    required List<String> couponCodes,
    required String name,
    required String phone,
    required String address,
    required String city,
    String? notes,
    PaymentMethod paymentMethod = PaymentMethod.cash,
    String? addressId,
  });

  Future<List<CustomerOrderModel>> getMyOrders();

  Future<void> cancelOrder(String orderId);
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  const OrdersRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<String> placeOrder({
    required List<OrderLineRequest> items,
    required List<String> couponCodes,
    required String name,
    required String phone,
    required String address,
    required String city,
    String? notes,
    PaymentMethod paymentMethod = PaymentMethod.cash,
    String? addressId,
  }) async {
    final checkoutId = await _client.rpc<dynamic>(
      'place_order_v2',
      params: {
        'p_items': [
          for (final i in items)
            {'variant_id': i.variantId, 'quantity': i.quantity},
        ],
        'p_coupon_codes': couponCodes,
        'p_name': name,
        'p_phone': phone,
        'p_address': address,
        'p_city': city,
        'p_notes': notes,
        'p_payment_method': paymentMethod.dbValue,
        'p_address_id': addressId,
      },
    );
    return checkoutId as String;
  }

  @override
  Future<List<CustomerOrderModel>> getMyOrders() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return const [];
    final rows = await _client
        .from('orders')
        .select('*, stores(name), order_items(*)')
        .eq('customer_id', uid)
        .order('created_at', ascending: false);
    return rows.map(CustomerOrderModel.fromJson).toList();
  }

  @override
  Future<void> cancelOrder(String orderId) async {
    await _client.rpc<dynamic>(
      'set_order_status',
      params: {'p_order': orderId, 'p_status': 'cancelled'},
    );
  }
}
