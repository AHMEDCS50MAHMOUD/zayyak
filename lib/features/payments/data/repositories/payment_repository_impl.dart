import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/payments/data/datasources/payments_remote_datasource.dart';
import 'package:zayyak/features/payments/domain/entities/payment_log.dart';
import 'package:zayyak/features/payments/domain/entities/payment_status.dart';
import 'package:zayyak/features/payments/domain/repositories/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl(this._remote);
  final PaymentsRemoteDataSource _remote;

  @override
  Future<Either<Failure, Unit>> setPaymentStatus({
    required String orderId,
    required PaymentStatus status,
  }) =>
      guardCall(() async {
        await _remote.setPaymentStatus(
          orderId: orderId,
          status:  status.name,
        );
        return unit;
      });

  @override
  Future<Either<Failure, List<PaymentLog>>> getOrderPaymentLogs(
          String orderId) =>
      guardCall<List<PaymentLog>>(
          () => _remote.getOrderPaymentLogs(orderId));
}
