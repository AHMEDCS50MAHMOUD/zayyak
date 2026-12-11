import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/subscriptions/domain/entities/subscription_info.dart';
import 'package:zayyak/features/subscriptions/domain/usecases/record_payment.dart';
import 'package:zayyak/features/subscriptions/presentation/providers/subscriptions_providers.dart';
import 'package:zayyak/features/subscriptions/presentation/widgets/subscription_status_chip.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';

class AdminSubscriptionsScreen extends ConsumerStatefulWidget {
  const AdminSubscriptionsScreen({super.key});

  @override
  ConsumerState<AdminSubscriptionsScreen> createState() =>
      _AdminSubscriptionsScreenState();
}

class _AdminSubscriptionsScreenState
    extends ConsumerState<AdminSubscriptionsScreen> {
  String _filter = 'all'; // all | active | expiring | expired

  void _toast(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _recordPayment(SubscriptionInfo info) async {
    final formKey = GlobalKey<FormState>();
    final amountCtrl = TextEditingController(
      text: info.monthlyPrice.toInt().toString(),
    );
    int months = 1;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تجديد متجر ${info.storeId}'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'المبلغ (ج.م)'),
                validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0
                    ? 'أدخل مبلغاً صحيحاً'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: months,
                decoration: const InputDecoration(labelText: 'عدد الأشهر'),
                items: [1, 2, 3, 6, 12]
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                              '$m ${m == 1 ? 'شهر' : 'أشهر'}'),
                        ))
                    .toList(),
                onChanged: (v) => months = v ?? 1,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('تسجيل'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final result = await ref.read(recordPaymentUseCaseProvider)(
      RecordPaymentParams(
        storeId: info.storeId,
        amount: double.parse(amountCtrl.text),
        months: months,
      ),
    );
    if (!mounted) return;
    result.match(
      (failure) => _toast(failure.message),
      (_) {
        _toast('تم تسجيل الدفعة بنجاح');
        ref.invalidate(allSubscriptionsProvider);
      },
    );
  }

  Future<void> _suspendExpired() async {
    final result = await ref
        .read(subscriptionWriterProvider)
        .suspendExpiredStores();
    if (!mounted) return;
    result.match(
      (failure) => _toast(failure.message),
      (count) {
        _toast('تم تعليق $count متجر منتهي الاشتراك');
        ref.invalidate(allSubscriptionsProvider);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final subs = ref.watch(allSubscriptionsProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('إدارة الاشتراكات'),
        backgroundColor: AppColors.cream,
        actions: [
          IconButton(
            tooltip: 'تعليق المنتهية',
            icon: const Icon(Icons.pause_circle_outline),
            onPressed: _suspendExpired,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(allSubscriptionsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              children: [
                _chip('الكل', 'all'),
                const SizedBox(width: 8),
                _chip('نشط', 'active'),
                const SizedBox(width: 8),
                _chip('ينتهي قريباً', 'expiring'),
                const SizedBox(width: 8),
                _chip('منتهي', 'expired'),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: subs.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.taupe)),
              error: (e, _) => EmptyState(
                icon: Icons.wifi_off_outlined,
                title: 'تعذر التحميل',
                actionLabel: 'إعادة المحاولة',
                onAction: () => ref.invalidate(allSubscriptionsProvider),
              ),
              data: (items) {
                final filtered = _filtered(items);
                if (filtered.isEmpty) {
                  return const EmptyState(
                    icon: Icons.subscriptions_outlined,
                    title: 'لا توجد اشتراكات',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) => _SubCard(
                    info: filtered[index],
                    onRecordPayment: () => _recordPayment(filtered[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<SubscriptionInfo> _filtered(List<SubscriptionInfo> items) {
    return switch (_filter) {
      'active' => items.where((i) => i.isActive && !i.expiringSoon).toList(),
      'expiring' => items.where((i) => i.expiringSoon).toList(),
      'expired' => items.where((i) => i.isExpired).toList(),
      _ => items,
    };
  }

  Widget _chip(String label, String value) {
    final selected = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.charcoal : AppColors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
              color: selected ? AppColors.charcoal : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected ? AppColors.white : AppColors.charcoal,
          ),
        ),
      ),
    );
  }
}

class _SubCard extends StatelessWidget {
  const _SubCard({required this.info, required this.onRecordPayment});

  final SubscriptionInfo info;
  final VoidCallback onRecordPayment;

  @override
  Widget build(BuildContext context) {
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
                child: Text(
                  'متجر ${info.storeId}',
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              SubscriptionStatusChip(info: info),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'باقة ${info.planName} · ${formatMoney(info.monthlyPrice)}/شهر',
            style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 12,
                color: AppColors.mutedText),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.event_outlined,
                  size: 14, color: AppColors.mutedText),
              const SizedBox(width: 4),
              Text(
                'ينتهي ${formatDateTime(info.currentPeriodEnd)}',
                style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12,
                    color: AppColors.mutedText),
              ),
              if (!info.isExpired) ...[
                const SizedBox(width: 8),
                Text(
                  '(${info.daysRemaining.toInt()} يوم)',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: info.expiringSoon
                        ? AppColors.warning
                        : AppColors.success,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onRecordPayment,
              icon: const Icon(Icons.payments_outlined, size: 16),
              label: const Text('تسجيل دفعة / تجديد'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.taupe,
                side: const BorderSide(color: AppColors.taupe),
                textStyle: const TextStyle(
                    fontFamily: AppFonts.family, fontWeight: FontWeight.w600),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
