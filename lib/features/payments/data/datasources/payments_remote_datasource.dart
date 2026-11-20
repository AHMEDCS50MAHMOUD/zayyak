import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/payments/data/models/payment_log_model.dart';

abstract interface class PaymentsRemoteDataSource {
  Future<void> setPaymentStatus({
    required String orderId,
    required String status,
  });

  Future<List<PaymentLogModel>> getOrderPaymentLogs(String orderId);
}

class PaymentsRemoteDataSourceImpl implements PaymentsRemoteDataSource {
  const PaymentsRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<void> setPaymentStatus({
    required String orderId,
    required String status,
  }) async {
    await _client.rpc<dynamic>(
      'set_payment_status',
      params: {'p_order': orderId, 'p_status': status},
    );
  }

  @override
  Future<List<PaymentLogModel>> getOrderPaymentLogs(String orderId) async {
    final rows = await _client
        .from('payment_logs')
        .select()
        .eq('order_id', orderId)
        .order('created_at', ascending: false);
    return rows.map(PaymentLogModel.fromJson).toList();
  }
}
