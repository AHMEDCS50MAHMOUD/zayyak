import 'package:equatable/equatable.dart';

class SubscriptionInfo extends Equatable {
  const SubscriptionInfo({
    required this.storeId,
    required this.planName,
    required this.monthlyPrice,
    required this.isActive,
    required this.isExpired,
    required this.expiringSoon,
    required this.daysRemaining,
    required this.currentPeriodEnd,
    this.currentPeriodStart,
  });

  final String storeId;
  final String planName;
  final double monthlyPrice;
  final bool isActive;
  final bool isExpired;
  final bool expiringSoon;
  final double daysRemaining;
  final DateTime currentPeriodEnd;
  final DateTime? currentPeriodStart;

  String get statusLabel {
    if (isExpired) return 'منتهي';
    if (expiringSoon) return 'ينتهي قريباً';
    if (isActive) return 'نشط';
    return 'غير نشط';
  }

  @override
  List<Object?> get props => [
        storeId,
        planName,
        monthlyPrice,
        isActive,
        isExpired,
        expiringSoon,
        daysRemaining,
        currentPeriodEnd,
        currentPeriodStart,
      ];
}
