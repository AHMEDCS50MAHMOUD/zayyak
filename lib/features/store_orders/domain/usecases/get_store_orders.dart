import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/store_orders/domain/entities/store_order.dart';
import 'package:zayyak/features/store_orders/domain/repositories/store_orders_reader.dart';

/// Param = the store id.
class GetStoreOrders implements UseCase<List<StoreOrder>, String> {
  const GetStoreOrders(this._reader);
  final StoreOrdersReader _reader;

  @override
  Future<Either<Failure, List<StoreOrder>>> call(String storeId) =>
      _reader.getStoreOrders(storeId);
}
