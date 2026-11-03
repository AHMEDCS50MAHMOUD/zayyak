import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon.dart';

abstract interface class CouponReader {
  Future<Either<Failure, List<Coupon>>> getStoreCoupons(String storeId);
}
