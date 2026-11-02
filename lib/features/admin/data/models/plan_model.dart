import 'package:zayyak/features/admin/domain/entities/plan.dart';

class PlanModel extends Plan {
  const PlanModel({
    required super.id,
    required super.name,
    required super.monthlyPrice,
    required super.commissionPercent,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id'] as String,
      name: json['name'] as String,
      monthlyPrice: (json['monthly_price'] as num).toDouble(),
      commissionPercent: (json['commission_percent'] as num).toDouble(),
    );
  }
}
