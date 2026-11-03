import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/orders/domain/repositories/customer_orders_repository.dart';

/// Param = the order id.
class CancelOrder implements UseCase<Unit, String> {
  const CancelOrder(this._repository);
  final CustomerOrdersRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String orderId) =>
      _repository.cancelOrder(orderId);
}
