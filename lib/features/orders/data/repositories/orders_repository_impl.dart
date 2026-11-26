import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:zayyak/features/orders/domain/entities/customer_order.dart';
import 'package:zayyak/features/orders/domain/entities/order_line_request.dart';
import 'package:zayyak/features/orders/domain/repositories/customer_orders_repository.dart';
import 'package:zayyak/features/orders/domain/repositories/order_placer.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';

class OrdersRepositoryImpl implements OrderPlacer, CustomerOrdersRepository {
  const OrdersRepositoryImpl(this._remote);
  final OrdersRemoteDataSource _remote;

  @override
  Future<Either<Failure, String>> placeOrder({
    required List<OrderLineRequest> items,
    required List<String> couponCodes,
    required String name,
    required String phone,
    required String address,
    required String city,
    String? notes,
    PaymentMethod paymentMethod = PaymentMethod.cash,
    String? addressId,
  }) =>
      guardCall(
        () => _remote.placeOrder(
          items: items,
          couponCodes: couponCodes,
          name: name,
          phone: phone,
          address: address,
          city: city,
          notes: notes,
          paymentMethod: paymentMethod,
          addressId: addressId,
        ),
      );

  @override
  Future<Either<Failure, List<CustomerOrder>>> getMyOrders() =>
      guardCall<List<CustomerOrder>>(_remote.getMyOrders);

  @override
  Future<Either<Failure, Unit>> cancelOrder(String orderId) =>
      guardCall(() async {
        await _remote.cancelOrder(orderId);
        return unit;
      });
}
