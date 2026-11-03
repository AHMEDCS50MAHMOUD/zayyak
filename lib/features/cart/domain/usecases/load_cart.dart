import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/cart/domain/entities/cart.dart';
import 'package:zayyak/features/cart/domain/repositories/cart_repository.dart';

/// Param = the signed-in user's id (each user has their own saved cart).
class LoadCart implements UseCase<Cart, String> {
  const LoadCart(this._repository);
  final CartRepository _repository;

  @override
  Future<Either<Failure, Cart>> call(String userId) =>
      _repository.loadCart(userId);
}
