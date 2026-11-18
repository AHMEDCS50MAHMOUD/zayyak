import 'package:zayyak/features/subscriptions/domain/entities/subscription_info.dart';

class SubscriptionInfoModel extends SubscriptionInfo {
  const SubscriptionInfoModel({
    required super.storeId,
    required super.planName,
    required super.monthlyPrice,
    required super.isActive,
    required super.isExpired,
    required super.expiringSoon,
    required super.daysRemaining,
    required super.currentPeriodEnd,
    super.currentPeriodStart,
  });

  factory SubscriptionInfoModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionInfoModel(
      storeId: json['store_id'] as String,
      planName: json['plan_name'] as String,
      monthlyPrice: (json['monthly_price'] as num).toDouble(),
      isActive: (json['is_active'] as bool?) ?? false,
      isExpired: (json['is_expired'] as bool?) ?? true,
      expiringSoon: (json['expiring_soon'] as bool?) ?? false,
      daysRemaining: (json['days_remaining'] as num?)?.toDouble() ?? 0,
      currentPeriodEnd:
          DateTime.parse(json['current_period_end'] as String).toLocal(),
      currentPeriodStart: json['current_period_start'] == null
          ? null
          : DateTime.parse(json['current_period_start'] as String).toLocal(),
    );
  }
}
