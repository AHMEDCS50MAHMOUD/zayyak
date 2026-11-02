import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/stores/data/models/store_model.dart';

abstract interface class StoreRemoteDataSource {
  Future<StoreModel?> getMyStore();

  Future<void> registerStore({
    required String name,
    required String slug,
    required String city,
    required String phone,
    String? whatsappNumber,
    String? description,
  });
}

class StoreRemoteDataSourceImpl implements StoreRemoteDataSource {
  const StoreRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<StoreModel?> getMyStore() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;
    final row =
        await _client.from('stores').select().eq('owner_id', uid).maybeSingle();
    return row == null ? null : StoreModel.fromJson(row);
  }

  @override
  Future<void> registerStore({
    required String name,
    required String slug,
    required String city,
    required String phone,
    String? whatsappNumber,
    String? description,
  }) async {
    await _client.rpc<dynamic>(
      'register_store',
      params: {
        'p_name': name,
        'p_slug': slug,
        'p_city': city,
        'p_phone': phone,
        'p_whatsapp': whatsappNumber,
        'p_description': description,
      },
    );
  }
}
