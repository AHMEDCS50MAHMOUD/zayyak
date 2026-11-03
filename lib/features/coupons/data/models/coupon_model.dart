import 'package:zayyak/features/coupons/domain/entities/coupon.dart';
import 'package:zayyak/features/coupons/domain/entities/discount_type.dart';

class CouponModel extends Coupon {
  const CouponModel({
    required super.id,
    required super.storeId,
    required super.code,
    required super.type,
    required super.value,
    required super.minOrder,
    required super.usedCount,
    required super.isActive,
    super.maxUses,
    super.expiresAt,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    final expires = json['expires_at'] as String?;
    return CouponModel(
      id: json['id'] as String,
      storeId: json['store_id'] as String,
      code: json['code'] as String,
      type: DiscountType.fromString(json['type'] as String),
      value: (json['value'] as num).toDouble(),
      minOrder: (json['min_order'] as num).toDouble(),
      maxUses: (json['max_uses'] as num?)?.toInt(),
      usedCount: (json['used_count'] as num).toInt(),
      expiresAt: expires == null ? null : DateTime.parse(expires),
      isActive: json['is_active'] as bool,
    );
  }
}
