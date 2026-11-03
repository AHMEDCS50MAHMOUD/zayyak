import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon.dart';
import 'package:zayyak/features/coupons/domain/repositories/coupon_reader.dart';

/// Param = the store id.
class GetStoreCoupons implements UseCase<List<Coupon>, String> {
  const GetStoreCoupons(this._reader);
  final CouponReader _reader;

  @override
  Future<Either<Failure, List<Coupon>>> call(String storeId) =>
      _reader.getStoreCoupons(storeId);
}
