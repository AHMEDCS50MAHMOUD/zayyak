import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
import 'package:zayyak/features/addresses/domain/repositories/addresses_repository.dart';

class GetMyAddresses implements UseCase<List<CustomerAddress>, NoParams> {
  const GetMyAddresses(this._repository);
  final AddressesRepository _repository;

  @override
  Future<Either<Failure, List<CustomerAddress>>> call(NoParams params) =>
      _repository.getMyAddresses();
}
