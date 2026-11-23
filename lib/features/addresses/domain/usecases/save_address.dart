import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/addresses/domain/entities/address_draft.dart';
import 'package:zayyak/features/addresses/domain/repositories/addresses_repository.dart';

class SaveAddress implements UseCase<Unit, AddressDraft> {
  const SaveAddress(this._repository);
  final AddressesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AddressDraft draft) =>
      _repository.saveAddress(draft);
}
