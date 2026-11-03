import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';

abstract interface class OrderStatusUpdater {
  Future<Either<Failure, Unit>> setStatus({
    required String orderId,
    required OrderStatus status,
  });
}
