import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/subscriptions/domain/repositories/subscription_writer.dart';

class RecordPayment implements UseCase<Unit, RecordPaymentParams> {
  const RecordPayment(this._writer);
  final SubscriptionWriter _writer;

  @override
  Future<Either<Failure, Unit>> call(RecordPaymentParams params) =>
      _writer.recordPayment(
        storeId: params.storeId,
        amount: params.amount,
        months: params.months,
      );
}

class RecordPaymentParams extends Equatable {
  const RecordPaymentParams({
    required this.storeId,
    required this.amount,
    required this.months,
  });

  final String storeId;
  final double amount;
  final int months;

  @override
  List<Object?> get props => [storeId, amount, months];
}
