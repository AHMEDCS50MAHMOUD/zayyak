import 'package:equatable/equatable.dart';

/// What the admin submits when creating or editing a plan.
class PlanDraft extends Equatable {
  const PlanDraft({
    required this.name,
    required this.monthlyPrice,
    required this.commissionPercent,
    required this.sortOrder,
    required this.isActive,
    this.id,
    this.description,
  });

  /// null = create a new plan.
  final String? id;
  final String name;
  final double monthlyPrice;

  /// Percentage taken from each order. 0 = the plan has no per-order commission.
  final double commissionPercent;
  final String? description;
  final int sortOrder;
  final bool isActive;

  @override
  List<Object?> get props => [
        id,
        name,
        monthlyPrice,
        commissionPercent,
        description,
        sortOrder,
        isActive,
      ];
}
