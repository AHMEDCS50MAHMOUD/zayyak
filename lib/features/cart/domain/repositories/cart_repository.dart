import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/cart/domain/entities/cart.dart';

abstract interface class CartRepository {
  Future<Either<Failure, Cart>> loadCart(String userId);

  Future<Either<Failure, Unit>> saveCart(String userId, Cart cart);
}
