import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/coupons/domain/repositories/coupon_writer.dart';

/// Param = the coupon id.
class DeleteCoupon implements UseCase<Unit, String> {
  const DeleteCoupon(this._writer);
  final CouponWriter _writer;

  @override
  Future<Either<Failure, Unit>> call(String couponId) =>
      _writer.deleteCoupon(couponId);
}
