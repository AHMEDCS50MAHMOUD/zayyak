import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';

/// The store's first letter on forest green with a fine gold ring.
/// Used wherever a store logo would go (the database has no logo column).
class StoreMonogram extends StatelessWidget {
  const StoreMonogram({
    required this.name,
    this.size = 48,
    this.onDark = false,
    super.key,
  });

  final String name;
  final double size;

  /// Ivory disc with a green letter, for use on a green background.
  final bool onDark;

  String get _initial {
    final text = name.trim();
    if (text.isEmpty) return '؟';
    return String.fromCharCode(text.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onDark ? AppColors.ivory : AppColors.forest,
        border: Border.all(color: AppColors.gold, width: 1.4),
      ),
      child: Text(
        _initial,
        style: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
          height: 1,
          color: onDark ? AppColors.forest : AppColors.ivory,
        ),
      ),
    );
  }
}
