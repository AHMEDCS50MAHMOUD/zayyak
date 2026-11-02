import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/admin/domain/repositories/store_moderation_repository.dart';

class ApproveStore implements UseCase<Unit, ApproveStoreParams> {
  const ApproveStore(this._repository);
  final StoreModerationRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ApproveStoreParams params) =>
      _repository.approveStore(
        storeId: params.storeId,
        planId: params.planId,
      );
}

class ApproveStoreParams extends Equatable {
  const ApproveStoreParams({required this.storeId, required this.planId});
  final String storeId;
  final String planId;

  @override
  List<Object?> get props => [storeId, planId];
}
