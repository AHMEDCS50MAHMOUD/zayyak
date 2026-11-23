import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/addresses/domain/entities/address_draft.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';

abstract interface class AddressesRepository {
  Future<Either<Failure, List<CustomerAddress>>> getMyAddresses();

  Future<Either<Failure, Unit>> saveAddress(AddressDraft draft);

  Future<Either<Failure, Unit>> deleteAddress(String addressId);

  Future<Either<Failure, Unit>> setDefault(String addressId);
}
