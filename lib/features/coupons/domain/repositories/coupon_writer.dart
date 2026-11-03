import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon_draft.dart';

abstract interface class CouponWriter {
  Future<Either<Failure, Unit>> saveCoupon(CouponDraft draft);

  Future<Either<Failure, Unit>> deleteCoupon(String couponId);

  Future<Either<Failure, Unit>> setCouponActive({
    required String couponId,
    required bool isActive,
  });
}
