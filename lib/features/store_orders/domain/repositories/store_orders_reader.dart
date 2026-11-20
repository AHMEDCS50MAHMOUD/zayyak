import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/store_orders/domain/entities/store_order.dart';

abstract interface class StoreOrdersReader {
  Future<Either<Failure, List<StoreOrder>>> getStoreOrders(String storeId);

  Future<Either<Failure, List<StoreOrder>>> getStoreOrdersPage(
    String storeId, {
    OrderStatus? status,
    required int offset,
    required int limit,
  });
}
