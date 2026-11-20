import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/payments/domain/entities/payment_log.dart';
import 'package:zayyak/features/payments/domain/entities/payment_status.dart';

abstract interface class PaymentRepository {
  /// Store owner: mark a cash order as paid (or refunded).
  Future<Either<Failure, Unit>> setPaymentStatus({
    required String orderId,
    required PaymentStatus status,
  });

  /// Get payment history for an order.
  Future<Either<Failure, List<PaymentLog>>> getOrderPaymentLogs(
      String orderId);
}
