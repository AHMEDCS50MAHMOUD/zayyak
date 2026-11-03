import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/cart/domain/entities/cart.dart';
import 'package:zayyak/features/cart/domain/repositories/cart_repository.dart';

class SaveCart implements UseCase<Unit, SaveCartParams> {
  const SaveCart(this._repository);
  final CartRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SaveCartParams params) =>
      _repository.saveCart(params.userId, params.cart);
}

class SaveCartParams extends Equatable {
  const SaveCartParams({required this.userId, required this.cart});
  final String userId;
  final Cart cart;

  @override
  List<Object?> get props => [userId, cart];
}
