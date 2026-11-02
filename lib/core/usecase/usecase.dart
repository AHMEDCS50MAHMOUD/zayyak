import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';

abstract interface class UseCase<Output, Params> {
  Future<Either<Failure, Output>> call(Params params);
}

class NoParams {
  const NoParams();
}
