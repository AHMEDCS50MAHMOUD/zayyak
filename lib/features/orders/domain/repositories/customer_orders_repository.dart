import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/orders/domain/entities/customer_order.dart';

abstract interface class CustomerOrdersRepository {
  Future<Either<Failure, List<CustomerOrder>>> getMyOrders();

  Future<Either<Failure, Unit>> cancelOrder(String orderId);
}
