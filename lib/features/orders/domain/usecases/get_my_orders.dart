import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/orders/domain/entities/customer_order.dart';
import 'package:zayyak/features/orders/domain/repositories/customer_orders_repository.dart';

class GetMyOrders implements UseCase<List<CustomerOrder>, NoParams> {
  const GetMyOrders(this._repository);
  final CustomerOrdersRepository _repository;

  @override
  Future<Either<Failure, List<CustomerOrder>>> call(NoParams params) =>
      _repository.getMyOrders();
}
