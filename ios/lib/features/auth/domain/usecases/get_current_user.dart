import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/auth/domain/entities/app_user.dart';
import 'package:zayyak/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUser implements UseCase<AppUser?, NoParams> {
  const GetCurrentUser(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser?>> call(NoParams params) =>
      _repository.getCurrentUser();
}
