import 'package:equatable/equatable.dart';

/// The period the admin dashboard is showing.
/// [from] is inclusive and [to] exclusive, both at local midnight.
class DashboardRange extends Equatable {
  const DashboardRange({
    required this.from,
    required this.to,
    required this.label,
  });

  /// The last [days] calendar days, today included.
  factory DashboardRange.lastDays(int days, {DateTime? now}) {
    final n = now ?? DateTime.now();
    return DashboardRange(
      from: DateTime(n.year, n.month, n.day - (days - 1)),
      to: DateTime(n.year, n.month, n.day + 1),
      label: 'آخر $days يوم',
    );
  }

  /// From the start of [first] to the end of [last] (both days included).
  factory DashboardRange.custom(DateTime first, DateTime last) {
    return DashboardRange(
      from: DateTime(first.year, first.month, first.day),
      to: DateTime(last.year, last.month, last.day + 1),
      label: 'فترة مخصصة',
    );
  }

  final DateTime from;
  final DateTime to;
  final String label;

  /// Number of calendar days covered (robust to daylight-saving changes).
  int get days => (to.difference(from).inHours / 24).round();

  @override
  List<Object?> get props => [from, to, label];
}
