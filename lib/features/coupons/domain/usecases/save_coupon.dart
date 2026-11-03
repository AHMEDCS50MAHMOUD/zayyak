import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon_draft.dart';
import 'package:zayyak/features/coupons/domain/repositories/coupon_writer.dart';

class SaveCoupon implements UseCase<Unit, CouponDraft> {
  const SaveCoupon(this._writer);
  final CouponWriter _writer;

  @override
  Future<Either<Failure, Unit>> call(CouponDraft draft) =>
      _writer.saveCoupon(draft);
}
