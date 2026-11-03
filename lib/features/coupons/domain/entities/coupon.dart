import 'package:equatable/equatable.dart';
import 'package:zayyak/features/coupons/domain/entities/discount_type.dart';

class Coupon extends Equatable {
  const Coupon({
    required this.id,
    required this.storeId,
    required this.code,
    required this.type,
    required this.value,
    required this.minOrder,
    required this.usedCount,
    required this.isActive,
    this.maxUses,
    this.expiresAt,
  });

  final String id;
  final String storeId;
  final String code;
  final DiscountType type;
  final double value;
  final double minOrder;
  final int? maxUses;
  final int usedCount;
  final DateTime? expiresAt;
  final bool isActive;

  bool get isExpired {
    final expiry = expiresAt;
    return expiry != null && expiry.isBefore(DateTime.now());
  }

  bool get isExhausted {
    final max = maxUses;
    return max != null && usedCount >= max;
  }

  /// Can a customer use it right now?
  bool get isUsable => isActive && !isExpired && !isExhausted;

  @override
  List<Object?> get props => [
        id,
        storeId,
        code,
        type,
        value,
        minOrder,
        maxUses,
        usedCount,
        expiresAt,
        isActive,
      ];
}
