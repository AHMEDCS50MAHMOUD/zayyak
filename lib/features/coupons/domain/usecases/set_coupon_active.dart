import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/coupons/domain/repositories/coupon_writer.dart';

class SetCouponActive implements UseCase<Unit, SetCouponActiveParams> {
  const SetCouponActive(this._writer);
  final CouponWriter _writer;

  @override
  Future<Either<Failure, Unit>> call(SetCouponActiveParams params) =>
      _writer.setCouponActive(
        couponId: params.couponId,
        isActive: params.isActive,
      );
}

class SetCouponActiveParams extends Equatable {
  const SetCouponActiveParams({required this.couponId, required this.isActive});
  final String couponId;
  final bool isActive;

  @override
  List<Object?> get props => [couponId, isActive];
}
