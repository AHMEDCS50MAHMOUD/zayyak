import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/addresses/data/models/customer_address_model.dart';
import 'package:zayyak/features/addresses/domain/entities/address_draft.dart';

abstract interface class AddressesRemoteDataSource {
  Future<List<CustomerAddressModel>> getMyAddresses();
  Future<void> saveAddress(AddressDraft draft, String customerId);
  Future<void> deleteAddress(String addressId);
  Future<void> setDefault(String addressId);
}

class AddressesRemoteDataSourceImpl implements AddressesRemoteDataSource {
  const AddressesRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  @override
  Future<List<CustomerAddressModel>> getMyAddresses() async {
    final rows = await _client
        .from('customer_addresses')
        .select()
        .eq('customer_id', _uid)
        .order('is_default', ascending: false)
        .order('created_at', ascending: false);
    return rows.map(CustomerAddressModel.fromJson).toList();
  }

  @override
  Future<void> saveAddress(AddressDraft draft, String customerId) async {
    final data = CustomerAddressModel.draftToJson(draft, customerId);
    final id = draft.id;
    if (id == null) {
      await _client.from('customer_addresses').insert(data);
    } else {
      await _client
          .from('customer_addresses')
          .update(data)
          .eq('id', id);
    }
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    await _client.from('customer_addresses').delete().eq('id', addressId);
  }

  @override
  Future<void> setDefault(String addressId) async {
    await _client.rpc<dynamic>(
      'set_default_address',
      params: {'p_address': addressId},
    );
  }
}
