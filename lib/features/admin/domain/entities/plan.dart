import 'package:equatable/equatable.dart';

class Plan extends Equatable {
  const Plan({
    required this.id,
    required this.name,
    required this.monthlyPrice,
    required this.commissionPercent,
  });

  final String id;
  final String name;
  final double monthlyPrice;
  final double commissionPercent;

  @override
  List<Object?> get props => [id, name, monthlyPrice, commissionPercent];
}
