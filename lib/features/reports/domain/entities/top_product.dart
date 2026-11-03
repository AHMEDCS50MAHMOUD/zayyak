import 'package:equatable/equatable.dart';

class TopProduct extends Equatable {
  const TopProduct({
    required this.name,
    required this.unitsSold,
    required this.revenue,
  });

  final String name;
  final int unitsSold;
  final double revenue;

  @override
  List<Object?> get props => [name, unitsSold, revenue];
}
