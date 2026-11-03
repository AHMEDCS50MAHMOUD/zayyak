import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/coupons/data/datasources/coupons_remote_datasource.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon_draft.dart';
import 'package:zayyak/features/coupons/domain/repositories/coupon_reader.dart';
import 'package:zayyak/features/coupons/domain/repositories/coupon_writer.dart';

class CouponsRepositoryImpl implements CouponReader, CouponWriter {
  const CouponsRepositoryImpl(this._remote);
  final CouponsRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Coupon>>> getStoreCoupons(String storeId) =>
      guardCall<List<Coupon>>(() => _remote.getStoreCoupons(storeId));

  @override
  Future<Either<Failure, Unit>> saveCoupon(CouponDraft draft) =>
      guardCall(() async {
        await _remote.saveCoupon(draft);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deleteCoupon(String couponId) =>
      guardCall(() async {
        await _remote.deleteCoupon(couponId);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setCouponActive({
    required String couponId,
    required bool isActive,
  }) =>
      guardCall(() async {
        await _remote.setCouponActive(couponId: couponId, isActive: isActive);
        return unit;
      });
}
