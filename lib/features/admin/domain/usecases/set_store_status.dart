import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/admin/domain/repositories/store_moderation_repository.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

class SetStoreStatus implements UseCase<Unit, SetStoreStatusParams> {
  const SetStoreStatus(this._repository);
  final StoreModerationRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SetStoreStatusParams params) =>
      _repository.setStoreStatus(
        storeId: params.storeId,
        status: params.status,
      );
}

class SetStoreStatusParams extends Equatable {
  const SetStoreStatusParams({required this.storeId, required this.status});
  final String storeId;
  final StoreStatus status;

  @override
  List<Object?> get props => [storeId, status];
}
