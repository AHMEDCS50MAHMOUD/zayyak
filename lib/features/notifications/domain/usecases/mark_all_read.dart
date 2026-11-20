import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/notifications/domain/repositories/notifications_repository.dart';

class MarkAllRead implements UseCase<Unit, NoParams> {
  const MarkAllRead(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.markAllRead();
}
