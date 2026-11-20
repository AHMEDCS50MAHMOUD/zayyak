import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/payments/domain/entities/payment_status.dart';
import 'package:zayyak/features/payments/domain/repositories/payment_repository.dart';

class SetPaymentStatus implements UseCase<Unit, SetPaymentStatusParams> {
  const SetPaymentStatus(this._repository);
  final PaymentRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SetPaymentStatusParams params) =>
      _repository.setPaymentStatus(
        orderId: params.orderId,
        status:  params.status,
      );
}

class SetPaymentStatusParams extends Equatable {
  const SetPaymentStatusParams({
    required this.orderId,
    required this.status,
  });
  final String orderId;
  final PaymentStatus status;

  @override
  List<Object?> get props => [orderId, status];
}
