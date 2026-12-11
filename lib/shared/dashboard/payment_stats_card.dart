import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/shared/dashboard/payment_stats.dart';

/// Collected vs outstanding money, cash vs online, failed / refunded counts.
class PaymentStatsCard extends StatelessWidget {
  const PaymentStatsCard({required this.stats, super.key});

  final PaymentStats stats;

  @override
  Widget build(BuildContext context) {
    final percent = (stats.collectedShare * 100).round();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.divider, width: .8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _Amount(
                  label: 'تم تحصيله',
                  amount: stats.paidAmount,
                  count: stats.paidCount,
                  color: AppColors.success,
                ),
              ),
              Expanded(
                child: _Amount(
                  label: 'لم يُحصَّل بعد',
                  amount: stats.unpaidAmount,
                  count: stats.unpaidCount,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: stats.collectedShare,
              minHeight: 8,
              color: AppColors.success,
              backgroundColor: AppColors.warning.withValues(alpha: 0.25),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'نسبة التحصيل $percent%',
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 11,
              color: AppColors.mutedText,
            ),
          ),
          const Divider(height: AppSpacing.lg),
          _Line(
            icon: Icons.payments_outlined,
            label: 'عند الاستلام',
            value: '${formatCount(stats.cashCount)} طلب · '
                '${formatMoney(stats.cashAmount)}',
          ),
          _Line(
            icon: Icons.credit_card_outlined,
            label: 'أونلاين',
            value: '${formatCount(stats.onlineCount)} طلب · '
                '${formatMoney(stats.onlineAmount)}',
          ),
          if (stats.failedCount > 0)
            _Line(
              icon: Icons.error_outline,
              label: 'فشل الدفع',
              value: '${formatCount(stats.failedCount)} طلب',
              color: AppColors.error,
            ),
          if (stats.refundedCount > 0)
            _Line(
              icon: Icons.undo_rounded,
              label: 'مُسترجع',
              value: '${formatCount(stats.refundedCount)} طلب',
              color: AppColors.info,
            ),
        ],
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.amount,
    required this.count,
    required this.color,
  });

  final String label;
  final double amount;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 12,
            color: AppColors.mutedText,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            formatMoney(amount),
            style: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
        Text(
          '${formatCount(count)} طلب',
          style: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 11,
            color: AppColors.lightText,
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.label,
    required this.value,
    this.color = AppColors.mutedText,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontFamily: AppFonts.family, fontSize: 13, color: color),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}
