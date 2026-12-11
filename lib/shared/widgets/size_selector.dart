import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';

class SizeSelector extends StatelessWidget {
  const SizeSelector({
    required this.sizes,
    required this.selected,
    required this.onSelect,
    this.enabledSizes,
    super.key,
  });

  final List<String> sizes;
  final String? selected;
  final ValueChanged<String> onSelect;
  final Set<String>? enabledSizes;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final size in sizes)
          _SizeChip(
            size: size,
            isSelected: selected == size,
            isEnabled: enabledSizes?.contains(size) ?? true,
            onTap: () => onSelect(size),
          ),
      ],
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.size,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  final String size;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 52,
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.charcoal : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(
            color: isSelected
                ? AppColors.charcoal
                : isEnabled
                    ? AppColors.border
                    : AppColors.divider,
          ),
        ),
        child: Center(
          child: Text(
            size,
            style: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
              color: isSelected
                  ? AppColors.white
                  : isEnabled
                      ? AppColors.charcoal
                      : AppColors.lightText,
              decoration: isEnabled
                  ? null
                  : TextDecoration.lineThrough,
            ),
          ),
        ),
      ),
    );
  }
}
