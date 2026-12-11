import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/products/presentation/widgets/product_options.dart';

class ColorSelector extends StatelessWidget {
  const ColorSelector({
    required this.colors,
    required this.selected,
    required this.onSelect,
    this.enabledColors,
    super.key,
  });

  final List<String> colors;
  final String selected;
  final ValueChanged<String> onSelect;

  /// If null, all colors are enabled.
  final Set<String>? enabledColors;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final color in colors)
          _ColorChip(
            colorName: color,
            isSelected: selected == color,
            isEnabled: enabledColors?.contains(color) ?? true,
            onTap: () => onSelect(color),
          ),
      ],
    );
  }
}

class _ColorChip extends StatelessWidget {
  const _ColorChip({
    required this.colorName,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  final String colorName;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final swatch = ProductOptions.colorSwatches[colorName];
    final isWhite = swatch == Colors.white;

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 2,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.charcoal : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCircle),
          border: Border.all(
            color: isSelected
                ? AppColors.charcoal
                : isEnabled
                    ? AppColors.border
                    : AppColors.divider,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (swatch != null) ...[
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isEnabled ? swatch : swatch.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                  border: isWhite
                      ? Border.all(color: AppColors.border)
                      : null,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              colorName,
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
          ],
        ),
      ),
    );
  }
}
