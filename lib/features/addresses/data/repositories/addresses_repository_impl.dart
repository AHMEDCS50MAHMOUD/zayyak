import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/addresses/data/datasources/addresses_remote_datasource.dart';
import 'package:zayyak/features/addresses/domain/entities/address_draft.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
import 'package:zayyak/features/addresses/domain/repositories/addresses_repository.dart';

class AddressesRepositoryImpl implements AddressesRepository {
  const AddressesRepositoryImpl(this._remote, this._client);
  final AddressesRemoteDataSource _remote;
  final SupabaseClient _client;

  @override
  Future<Either<Failure, List<CustomerAddress>>> getMyAddresses() =>
      guardCall<List<CustomerAddress>>(_remote.getMyAddresses);

  @override
  Future<Either<Failure, Unit>> saveAddress(AddressDraft draft) =>
      guardCall(() async {
        final uid = _client.auth.currentUser?.id;
        if (uid == null) throw Exception('not signed in');
        await _remote.saveAddress(draft, uid);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deleteAddress(String addressId) =>
      guardCall(() async {
        await _remote.deleteAddress(addressId);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setDefault(String addressId) =>
      guardCall(() async {
        await _remote.setDefault(addressId);
        return unit;
      });
}
