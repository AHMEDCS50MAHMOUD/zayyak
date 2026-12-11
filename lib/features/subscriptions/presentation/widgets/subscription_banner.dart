import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/subscriptions/presentation/providers/subscriptions_providers.dart';

/// Shows a warning banner in the store dashboard when subscription is
/// expired or expiring soon. Invisible when everything is fine.
class SubscriptionBanner extends ConsumerWidget {
  const SubscriptionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(mySubscriptionProvider).value;
    if (sub == null) return const SizedBox.shrink();
    if (!sub.isExpired && !sub.expiringSoon) return const SizedBox.shrink();

    final isExpired = sub.isExpired;
    final color = isExpired ? AppColors.error : AppColors.warning;
    final message = isExpired
        ? 'اشتراكك انتهى. تواصل مع الإدارة لتجديده.'
        : 'اشتراكك ينتهي خلال ${sub.daysRemaining.toInt()} أيام. تواصل مع الإدارة للتجديد.';

    return GestureDetector(
      onTap: () => context.push(AppRoutes.storeSubscription),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(
              isExpired ? Icons.warning_rounded : Icons.access_time_rounded,
              color: color,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 13,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_left, color: color, size: 18),
          ],
        ),
      ),
    );
  }
}
