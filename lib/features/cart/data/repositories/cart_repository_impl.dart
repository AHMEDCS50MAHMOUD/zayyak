import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:zayyak/features/cart/domain/entities/cart.dart';
import 'package:zayyak/features/cart/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(this._local);
  final CartLocalDataSource _local;

  @override
  Future<Either<Failure, Cart>> loadCart(String userId) =>
      guardCall(() async => Cart(await _local.load(userId)));

  @override
  Future<Either<Failure, Unit>> saveCart(String userId, Cart cart) =>
      guardCall(() async {
        await _local.save(userId, cart.items);
        return unit;
      });
}
