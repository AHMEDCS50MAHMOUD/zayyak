import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';

class PlanModel extends Plan {
  const PlanModel({
    required super.id,
    required super.name,
    required super.monthlyPrice,
    required super.commissionPercent,
    required super.isActive,
    super.description,
    super.sortOrder,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id'] as String,
      name: json['name'] as String,
      monthlyPrice: (json['monthly_price'] as num).toDouble(),
      commissionPercent: (json['commission_percent'] as num).toDouble(),
      isActive: json['is_active'] as bool,
      description: json['description'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}
