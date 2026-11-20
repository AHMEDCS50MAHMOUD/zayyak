import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/store_orders/data/datasources/store_orders_remote_datasource.dart';
import 'package:zayyak/features/store_orders/domain/entities/store_order.dart';
import 'package:zayyak/features/store_orders/domain/repositories/order_status_updater.dart';
import 'package:zayyak/features/store_orders/domain/repositories/store_orders_reader.dart';

class StoreOrdersRepositoryImpl
    implements StoreOrdersReader, OrderStatusUpdater {
  const StoreOrdersRepositoryImpl(this._remote);
  final StoreOrdersRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<StoreOrder>>> getStoreOrders(String storeId) =>
      guardCall<List<StoreOrder>>(() => _remote.getStoreOrders(storeId));

  @override
  Future<Either<Failure, List<StoreOrder>>> getStoreOrdersPage(
    String storeId, {
    OrderStatus? status,
    required int offset,
    required int limit,
  }) => guardCall<List<StoreOrder>>(
    () => _remote.getStoreOrdersPage(
      storeId,
      status: status,
      offset: offset,
      limit: limit,
    ),
  );

  @override
  Future<Either<Failure, Unit>> setStatus({
    required String orderId,
    required OrderStatus status,
  }) => guardCall(() async {
    await _remote.setStatus(orderId: orderId, status: status.name);
    return unit;
  });
}
