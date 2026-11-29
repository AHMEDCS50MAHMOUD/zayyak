import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/features/admin/presentation/providers/admin_dashboard_providers.dart';
import 'package:zayyak/shared/dashboard/range_selector_bar.dart';

/// The shared range chips, bound to the admin dashboard's selected period.
class DashboardRangeSelector extends ConsumerWidget {
  const DashboardRangeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RangeSelectorBar(
      range: ref.watch(dashboardRangeProvider),
      onChanged: ref.read(dashboardRangeProvider.notifier).select,
    );
  }
}
