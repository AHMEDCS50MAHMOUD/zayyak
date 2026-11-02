import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';

/// Lets FutureProviders surface a [Failure] through AsyncValue.error.
class FailureException implements Exception {
  const FailureException(this.failure);
  final Failure failure;

  @override
  String toString() => failure.message;
}

extension EitherFailureX<T> on Either<Failure, T> {
  T getOrThrow() => match<T>((f) => throw FailureException(f), (v) => v);
}
