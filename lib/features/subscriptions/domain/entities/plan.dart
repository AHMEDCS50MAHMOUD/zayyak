import 'package:equatable/equatable.dart';

class Plan extends Equatable {
  const Plan({
    required this.id,
    required this.name,
    required this.monthlyPrice,
    required this.commissionPercent,
    required this.isActive,
    this.description,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final double monthlyPrice;
  final double commissionPercent;
  final bool isActive;
  final String? description;
  final int sortOrder;

  @override
  List<Object?> get props =>
      [id, name, monthlyPrice, commissionPercent, isActive, description];
}
