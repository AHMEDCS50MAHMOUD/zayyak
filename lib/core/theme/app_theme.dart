import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/theme/app_typography.dart';

abstract final class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: const ColorScheme.light(
        primary:          AppColors.taupe,
        onPrimary:        AppColors.white,
        primaryContainer: AppColors.taupeLight,
        onPrimaryContainer: AppColors.taupeDark,
        secondary:        AppColors.charcoal,
        onSecondary:      AppColors.white,
        surface:          AppColors.white,
        onSurface:        AppColors.charcoal,
        outline:          AppColors.border,
        outlineVariant:   AppColors.divider,
        error:            AppColors.error,
      ),
      textTheme: AppTypography.textTheme,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor:    AppColors.cream,
        foregroundColor:    AppColors.charcoal,
        elevation:          0,
        scrolledUnderElevation: 0,
        centerTitle:        true,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize:   18,
          fontWeight: FontWeight.w600,
          color:      AppColors.charcoal,
          letterSpacing: 0.2,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarBrightness:          Brightness.light,
          statusBarIconBrightness:      Brightness.dark,
          statusBarColor:               Colors.transparent,
        ),
        iconTheme: IconThemeData(color: AppColors.charcoal, size: 22),
        actionsIconTheme: IconThemeData(color: AppColors.charcoal, size: 22),
      ),

      cardTheme: CardThemeData(
        color:        AppColors.card,
        elevation:    0,
        margin:       EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: const BorderSide(color: AppColors.divider, width: .8),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled:              true,
        fillColor:           AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical:   AppSpacing.sm + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide:   const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide:   const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide:   const BorderSide(color: AppColors.taupe, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide:   const BorderSide(color: AppColors.error),
        ),
        hintStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize:   14,
          color:      AppColors.mutedText,
        ),
        labelStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize:   14,
          color:      AppColors.mutedText,
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.charcoal,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.mutedText,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontSize:   15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
          elevation: 0,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.charcoal,
          side: const BorderSide(color: AppColors.charcoal, width: 1.2),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontSize:   15,
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.taupe,
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontSize:   14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor:   AppColors.surface,
        selectedColor:     AppColors.charcoal,
        labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
        secondaryLabelStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize:   13,
          color:      AppColors.white,
        ),
        side:              const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCircle),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical:   AppSpacing.xs,
        ),
      ),

      dividerTheme: const DividerThemeData(
        color:     AppColors.divider,
        thickness: .8,
        space:     1,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor:          AppColors.white,
        indicatorColor:           AppColors.taupe.withValues(alpha: 0.15),
        iconTheme:                WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.taupe
                : AppColors.mutedText,
            size:  22,
          ),
        ),
        labelTextStyle:           WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: 'Cairo',
            fontSize:   11,
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? AppColors.taupe
                : AppColors.mutedText,
          ),
        ),
        height:    64,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior:         SnackBarBehavior.floating,
        backgroundColor:  AppColors.charcoal,
        contentTextStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: AppColors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        titleTextStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize:   18,
          fontWeight: FontWeight.w700,
          color:      AppColors.charcoal,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize:   14,
          height:     1.6,
          color:      AppColors.mutedText,
        ),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.taupe,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.taupe
              : AppColors.mutedText,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.taupeLight
              : AppColors.border,
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.taupe
              : AppColors.border,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
