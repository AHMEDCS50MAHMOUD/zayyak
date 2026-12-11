import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_info.dart';
import 'package:zayyak/features/subscriptions/presentation/providers/subscriptions_providers.dart';
import 'package:zayyak/features/subscriptions/presentation/widgets/subscription_status_chip.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';

class StoreSubscriptionScreen extends ConsumerWidget {
  const StoreSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(mySubscriptionProvider);
    final payments = ref.watch(myPaymentsProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('الاشتراك'),
        backgroundColor: AppColors.cream,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(mySubscriptionProvider);
              ref.invalidate(myPaymentsProvider);
            },
          ),
        ],
      ),
      body: sub.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.taupe)),
        error: (e, _) => EmptyState(
          icon: Icons.wifi_off_outlined,
          title: 'تعذر التحميل',
          actionLabel: 'إعادة المحاولة',
          onAction: () => ref.invalidate(mySubscriptionProvider),
        ),
        data: (info) {
          if (info == null) {
            return const EmptyState(
              icon: Icons.subscriptions_outlined,
              title: 'لا يوجد اشتراك',
              subtitle: 'تواصل مع الإدارة لتفعيل اشتراكك',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _SubscriptionCard(info: info),
              const SizedBox(height: AppSpacing.lg),
              const Text(
                'سجل المدفوعات',
                style: TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              payments.when(
                loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.taupe)),
                error: (e, _) => Text(e.toString()),
                data: (items) {
                  if (items.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        'لا توجد مدفوعات مسجّلة بعد',
                        style: TextStyle(
                            fontFamily: AppFonts.family, color: AppColors.mutedText),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final p in items)
                        _PaymentTile(
                          amount: p.amount,
                          months: p.months,
                          paidAt: p.paidAt,
                          periodEnd: p.periodEndAfter,
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.taupe.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.taupeLight),
                ),
                child: const Text(
                  'لتجديد اشتراكك أو تغيير الباقة، تواصل مع فريق Zayyak على واتساب.',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 13,
                    color: AppColors.taupe,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.info});
  final SubscriptionInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.darkSection,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'باقة ${info.planName}',
                style: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
              SubscriptionStatusChip(info: info),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            formatMoney(info.monthlyPrice) + ' / شهر',
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 14,
              color: AppColors.lightText,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(color: Colors.white12),
          const SizedBox(height: AppSpacing.md),
          _InfoRow(
            label: 'تاريخ الانتهاء',
            value: formatDateTime(info.currentPeriodEnd),
          ),
          if (!info.isExpired)
            _InfoRow(
              label: 'الأيام المتبقية',
              value: '${info.daysRemaining.toInt()} يوم',
              valueColor: info.expiringSoon
                  ? AppColors.warning
                  : AppColors.taupeLight,
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor = AppColors.white,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 13,
                  color: AppColors.lightText)),
          Text(value,
              style: TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: valueColor)),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.amount,
    required this.months,
    required this.paidAt,
    required this.periodEnd,
  });

  final double amount;
  final int months;
  final DateTime paidAt;
  final DateTime periodEnd;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.divider, width: .8),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_outline,
                color: AppColors.success, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$months ${months == 1 ? 'شهر' : 'أشهر'} · ${formatMoney(amount)}',
                  style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.charcoal),
                ),
                Text(
                  'تم التسجيل ${formatDateTime(paidAt)}',
                  style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 11,
                      color: AppColors.mutedText),
                ),
              ],
            ),
          ),
          Text(
            'حتى ${formatShortDate(periodEnd)}',
            style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 11,
                color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}
