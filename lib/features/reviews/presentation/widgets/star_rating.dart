import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';

/// Read-only star display.
class StarRating extends StatelessWidget {
  const StarRating({
    required this.rating,
    this.size = 16,
    this.showValue = true,
    this.reviewCount,
    super.key,
  });

  final double rating;
  final double size;
  final bool showValue;
  final int? reviewCount;

  @override
  Widget build(BuildContext context) {
    if (rating == 0) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size, color: const Color(0xFFF5A623)),
        const SizedBox(width: 3),
        if (showValue)
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: size * 0.85,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
        if (reviewCount != null) ...[
          const SizedBox(width: 3),
          Text(
            '($reviewCount)',
            style: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: size * 0.75,
              color: AppColors.mutedText,
            ),
          ),
        ],
      ],
    );
  }
}

/// Interactive star picker for submitting a rating.
class StarPicker extends StatelessWidget {
  const StarPicker({
    required this.value,
    required this.onChanged,
    this.size = 36,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            onTap: () => onChanged(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Icon(
                i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                size: size,
                color: i <= value
                    ? const Color(0xFFF5A623)
                    : AppColors.border,
              ),
            ),
          ),
      ],
    );
  }
}
