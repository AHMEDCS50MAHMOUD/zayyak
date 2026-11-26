import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/admin/domain/entities/dashboard_range.dart';
import 'package:zayyak/features/admin/presentation/providers/admin_dashboard_providers.dart';

/// Chips: last 7 / 30 / 90 days, or a custom range (up to one year).
class DashboardRangeSelector extends ConsumerWidget {
  const DashboardRangeSelector({super.key});

  static const _presets = [7, 30, 90];

  Future<void> _pickCustom(
    BuildContext context,
    WidgetRef ref,
    DashboardRange current,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: current.from,
        end: DateTime(current.to.year, current.to.month, current.to.day - 1),
      ),
    );
    if (picked == null || !context.mounted) return;

    final range = DashboardRange.custom(picked.start, picked.end);
    if (range.days > 366) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر فترة لا تزيد عن سنة')),
      );
      return;
    }
    ref.read(dashboardRangeProvider.notifier).select(range);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(dashboardRangeProvider);
    final isCustom = !_presets.any((d) => range.label == 'آخر $d يوم');
    final customLabel = isCustom
        ? '${formatShortDate(range.from)} - '
            '${formatShortDate(DateTime(range.to.year, range.to.month, range.to.day - 1))}'
        : 'فترة مخصصة';

    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        children: [
          for (final days in _presets) ...[
            _RangeChip(
              label: 'آخر $days يوم',
              selected: range.label == 'آخر $days يوم',
              onTap: () => ref
                  .read(dashboardRangeProvider.notifier)
                  .select(DashboardRange.lastDays(days)),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          _RangeChip(
            label: customLabel,
            icon: Icons.date_range_outlined,
            selected: isCustom,
            onTap: () => _pickCustom(context, ref, range),
          ),
        ],
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.charcoal : AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCircle),
          border: Border.all(
            color: selected ? AppColors.charcoal : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.white : AppColors.charcoal,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? AppColors.white : AppColors.charcoal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
