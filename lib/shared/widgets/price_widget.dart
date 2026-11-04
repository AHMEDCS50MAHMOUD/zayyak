import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';

class PriceWidget extends StatelessWidget {
  const PriceWidget({
    required this.price,
    this.originalPrice,
    this.style,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    super.key,
  });

  final double price;
  final double? originalPrice;
  final TextStyle? style;
  final CrossAxisAlignment crossAxisAlignment;

  String _fmt(double v) {
    final str = v == v.roundToDouble()
        ? v.toInt().toString()
        : v.toStringAsFixed(2);
    return '$str ج.م';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle =
        style ?? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700);

    final original = originalPrice;
    if (original == null || original <= price) {
      return Text(
        _fmt(price),
        style: baseStyle?.copyWith(color: AppColors.charcoal),
      );
    }

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _fmt(price),
          style: baseStyle?.copyWith(color: AppColors.taupe),
        ),
        Text(
          _fmt(original),
          style: (style ?? theme.textTheme.bodySmall)?.copyWith(
            color: AppColors.mutedText,
            decoration: TextDecoration.lineThrough,
            decorationColor: AppColors.mutedText,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
