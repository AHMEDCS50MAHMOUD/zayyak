import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/shared/dashboard/dashboard_range.dart';

/// Chips: last 7 / 30 / 90 days, or a custom range (up to one year).
/// Stateless on purpose: the caller owns the selected [range].
class RangeSelectorBar extends StatelessWidget {
  const RangeSelectorBar({
    required this.range,
    required this.onChanged,
    super.key,
  });

  final DashboardRange range;
  final ValueChanged<DashboardRange> onChanged;

  static const _presets = [7, 30, 90];

  Future<void> _pickCustom(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: range.from,
        end: DateTime(range.to.year, range.to.month, range.to.day - 1),
      ),
    );
    if (picked == null || !context.mounted) return;

    final custom = DashboardRange.custom(picked.start, picked.end);
    if (custom.days > 366) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر فترة لا تزيد عن سنة')),
      );
      return;
    }
    onChanged(custom);
  }

  @override
  Widget build(BuildContext context) {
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
              onTap: () => onChanged(DashboardRange.lastDays(days)),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          _RangeChip(
            label: customLabel,
            icon: Icons.date_range_outlined,
            selected: isCustom,
            onTap: () => _pickCustom(context),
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
                fontFamily: AppFonts.family,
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
