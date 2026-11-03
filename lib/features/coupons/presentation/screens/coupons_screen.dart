import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon.dart';
import 'package:zayyak/features/coupons/domain/entities/discount_type.dart';
import 'package:zayyak/features/coupons/domain/usecases/set_coupon_active.dart';
import 'package:zayyak/features/coupons/presentation/providers/coupons_providers.dart';

class CouponsScreen extends ConsumerWidget {
  const CouponsScreen({super.key});

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setActive(
    BuildContext context,
    WidgetRef ref,
    Coupon coupon,
    bool value,
  ) async {
    final result = await ref.read(setCouponActiveUseCaseProvider)(
      SetCouponActiveParams(couponId: coupon.id, isActive: value),
    );
    if (!context.mounted) return;
    result.match<void>(
      (failure) => _toast(context, failure.message),
      (_) => ref.invalidate(storeCouponsProvider),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Coupon coupon,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الكوبون'),
        content: Text('سيتم حذف الكود ${coupon.code} نهائياً.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref.read(deleteCouponUseCaseProvider)(coupon.id);
    if (!context.mounted) return;
    result.match<void>(
      (failure) => _toast(context, failure.message),
      (_) {
        _toast(context, 'تم حذف الكوبون');
        ref.invalidate(storeCouponsProvider);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coupons = ref.watch(storeCouponsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الكوبونات'),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(storeCouponsProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.storeCouponForm),
        icon: const Icon(Icons.add),
        label: const Text('كوبون جديد'),
      ),
      body: coupons.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error.toString()),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(storeCouponsProvider),
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_offer_outlined, size: 72),
                  SizedBox(height: 12),
                  Text('لا توجد كوبونات بعد'),
                  SizedBox(height: 4),
                  Text('اضغط "كوبون جديد" لإنشاء أول كود خصم'),
                ],
              ),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final coupon = items[index];
                  return _CouponTile(
                    coupon: coupon,
                    onEdit: () => context.push(
                      AppRoutes.storeCouponForm,
                      extra: coupon,
                    ),
                    onDelete: () => _delete(context, ref, coupon),
                    onActiveChanged: (v) => _setActive(context, ref, coupon, v),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

String describeDiscount(Coupon coupon) => switch (coupon.type) {
      DiscountType.percent => 'خصم ${_trim(coupon.value)}%',
      DiscountType.fixed => 'خصم ${formatMoney(coupon.value)}',
    };

String _trim(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : '$value';

class _CouponTile extends StatelessWidget {
  const _CouponTile({
    required this.coupon,
    required this.onEdit,
    required this.onDelete,
    required this.onActiveChanged,
  });

  final Coupon coupon;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onActiveChanged;

  String get _status {
    if (coupon.isExpired) return 'منتهي';
    if (coupon.isExhausted) return 'استُنفد';
    if (!coupon.isActive) return 'موقوف';
    return 'فعّال';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final usage = coupon.maxUses == null
        ? 'استُخدم ${coupon.usedCount} مرة'
        : 'استُخدم ${coupon.usedCount} من ${coupon.maxUses}';

    final details = <String>[
      usage,
      if (coupon.minOrder > 0) 'حد أدنى ${formatMoney(coupon.minOrder)}',
      if (coupon.expiresAt != null)
        'ينتهي ${formatShortDate(coupon.expiresAt!.toLocal())}',
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          coupon.code,
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: Text(_status),
                          visualDensity: VisualDensity.compact,
                          side: BorderSide.none,
                          backgroundColor: coupon.isUsable
                              ? Colors.green.withValues(alpha: 0.12)
                              : theme.colorScheme.surfaceContainerHighest,
                        ),
                      ],
                    ),
                    Text(
                      describeDiscount(coupon),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(color: theme.colorScheme.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(details.join(' · '), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Switch(value: coupon.isActive, onChanged: onActiveChanged),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('تعديل')),
                  PopupMenuItem(value: 'delete', child: Text('حذف')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
