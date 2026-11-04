import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';

/// Zayyak typography scale using Cairo (Arabic) + system fallback.
/// Cairo font files must be placed at:
///   assets/fonts/Cairo-Regular.ttf
///   assets/fonts/Cairo-Medium.ttf
///   assets/fonts/Cairo-SemiBold.ttf
///   assets/fonts/Cairo-Bold.ttf
/// and declared in pubspec.yaml under flutter: fonts:
abstract final class AppTypography {
  static const String _family = 'Cairo';

  static const TextTheme textTheme = TextTheme(
    // Editorial / headlines
    displayLarge: TextStyle(
      fontFamily: _family,
      fontSize: 40,
      fontWeight: FontWeight.w700,
      letterSpacing: -1,
      height: 1.2,
      color: AppColors.charcoal,
    ),
    displayMedium: TextStyle(
      fontFamily: _family,
      fontSize: 32,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.25,
      color: AppColors.charcoal,
    ),
    displaySmall: TextStyle(
      fontFamily: _family,
      fontSize: 26,
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: AppColors.charcoal,
    ),

    // Screen titles
    headlineLarge: TextStyle(
      fontFamily: _family,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.3,
      color: AppColors.charcoal,
    ),
    headlineMedium: TextStyle(
      fontFamily: _family,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: AppColors.charcoal,
    ),
    headlineSmall: TextStyle(
      fontFamily: _family,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: AppColors.charcoal,
    ),

    // Body
    titleLarge: TextStyle(
      fontFamily: _family,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.5,
      color: AppColors.charcoal,
    ),
    titleMedium: TextStyle(
      fontFamily: _family,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 1.5,
      color: AppColors.charcoal,
    ),
    titleSmall: TextStyle(
      fontFamily: _family,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.5,
      color: AppColors.charcoal,
    ),
    bodyLarge: TextStyle(
      fontFamily: _family,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.6,
      color: AppColors.charcoal,
    ),
    bodyMedium: TextStyle(
      fontFamily: _family,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.6,
      color: AppColors.charcoal,
    ),
    bodySmall: TextStyle(
      fontFamily: _family,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: AppColors.mutedText,
    ),
    labelLarge: TextStyle(
      fontFamily: _family,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      color: AppColors.charcoal,
    ),
    labelMedium: TextStyle(
      fontFamily: _family,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
      color: AppColors.mutedText,
    ),
    labelSmall: TextStyle(
      fontFamily: _family,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      color: AppColors.mutedText,
    ),
  );
}
