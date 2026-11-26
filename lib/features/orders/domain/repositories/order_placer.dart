import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/orders/domain/entities/order_line_request.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';

abstract interface class OrderPlacer {
  /// Creates one order per store and returns the checkout id.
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
  });
}
