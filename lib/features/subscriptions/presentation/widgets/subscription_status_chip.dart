import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_info.dart';

class SubscriptionStatusChip extends StatelessWidget {
  const SubscriptionStatusChip({required this.info, super.key});

  final SubscriptionInfo info;

  @override
  Widget build(BuildContext context) {
    final Color color;
    if (info.isExpired) {
      color = AppColors.error;
    } else if (info.expiringSoon) {
      color = AppColors.warning;
    } else {
      color = AppColors.success;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        info.statusLabel,
        style: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
