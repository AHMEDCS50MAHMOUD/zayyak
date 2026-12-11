import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';

/// Plan, status and days left. Turns amber when the subscription is about to
/// end and red once it has ended. Opens the subscription page.
class StoreSubscriptionCard extends StatelessWidget {
  const StoreSubscriptionCard({required this.subscription, super.key});

  final SubscriptionSummary subscription;

  @override
  Widget build(BuildContext context) {
    final sub = subscription;
    final Color color;
    final IconData icon;
    final String headline;
    final String detail;

    if (sub.isExpired) {
      color = AppColors.error;
      icon = Icons.warning_rounded;
      headline = 'اشتراكك انتهى';
      detail = 'تواصل مع الإدارة لتجديد باقة ${sub.planName} وإعادة ظهور منتجاتك.';
    } else if (sub.expiringSoon) {
      color = AppColors.warning;
      icon = Icons.access_time_rounded;
      headline = 'ينتهي اشتراكك خلال ${sub.daysLeft} '
          '${sub.daysLeft == 1 ? 'يوم' : 'أيام'}';
      detail = 'باقة ${sub.planName} · ينتهي ${formatShortDate(sub.endsAt)}';
    } else {
      color = AppColors.success;
      icon = Icons.verified_rounded;
      headline = 'اشتراكك نشط';
      detail = 'باقة ${sub.planName} · متبقي ${sub.daysLeft} يوم '
          '(حتى ${formatShortDate(sub.endsAt)})';
    }

    return GestureDetector(
      onTap: () => context.push(AppRoutes.storeSubscription),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headline,
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  Text(
                    detail,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 12,
                      color: AppColors.mutedText,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_left_rounded, color: color),
          ],
        ),
      ),
    );
  }
}
