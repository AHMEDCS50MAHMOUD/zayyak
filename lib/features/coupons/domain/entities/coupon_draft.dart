import 'package:equatable/equatable.dart';
import 'package:zayyak/features/coupons/domain/entities/discount_type.dart';

/// What the store owner submits when creating or editing a coupon.
class CouponDraft extends Equatable {
  const CouponDraft({
    required this.storeId,
    required this.code,
    required this.type,
    required this.value,
    required this.minOrder,
    required this.isActive,
    this.id,
    this.maxUses,
    this.expiresAt,
  });

  /// null = create a new coupon.
  final String? id;
  final String storeId;
  final String code;
  final DiscountType type;
  final double value;
  final double minOrder;
  final int? maxUses;
  final DateTime? expiresAt;
  final bool isActive;

  @override
  List<Object?> get props =>
      [id, storeId, code, type, value, minOrder, maxUses, expiresAt, isActive];
}
