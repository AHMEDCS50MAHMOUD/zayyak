import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/admin/domain/entities/admin_store.dart';
import 'package:zayyak/features/admin/domain/repositories/store_moderation_repository.dart';

class GetAllStores implements UseCase<List<AdminStore>, NoParams> {
  const GetAllStores(this._repository);
  final StoreModerationRepository _repository;

  @override
  Future<Either<Failure, List<AdminStore>>> call(NoParams params) =>
      _repository.getStores();
}
