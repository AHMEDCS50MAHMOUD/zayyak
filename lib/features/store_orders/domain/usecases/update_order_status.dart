import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/store_orders/domain/repositories/order_status_updater.dart';

class UpdateOrderStatus implements UseCase<Unit, UpdateOrderStatusParams> {
  const UpdateOrderStatus(this._updater);
  final OrderStatusUpdater _updater;

  @override
  Future<Either<Failure, Unit>> call(UpdateOrderStatusParams params) =>
      _updater.setStatus(orderId: params.orderId, status: params.status);
}

class UpdateOrderStatusParams extends Equatable {
  const UpdateOrderStatusParams({required this.orderId, required this.status});
  final String orderId;
  final OrderStatus status;

  @override
  List<Object?> get props => [orderId, status];
}
