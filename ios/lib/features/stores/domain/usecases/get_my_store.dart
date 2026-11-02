import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';
import 'package:zayyak/features/stores/domain/repositories/store_repository.dart';

class GetMyStore implements UseCase<Store?, NoParams> {
  const GetMyStore(this._repository);
  final StoreRepository _repository;

  @override
  Future<Either<Failure, Store?>> call(NoParams params) =>
      _repository.getMyStore();
}
