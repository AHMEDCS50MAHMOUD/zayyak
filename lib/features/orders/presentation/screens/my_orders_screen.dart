import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/orders/domain/entities/customer_order.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/orders/presentation/providers/orders_providers.dart';
import 'package:zayyak/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';

class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  Future<void> _cancel(BuildContext ctx, WidgetRef ref, CustomerOrder order) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('إلغاء الطلب'),
        content: Text('هل تريد إلغاء طلبك من ${order.storeName}؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('لا')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('نعم')),
        ],
      ),
    );
    if (ok != true || !ctx.mounted) return;
    final result = await ref.read(cancelOrderUseCaseProvider)(order.id);
    if (!ctx.mounted) return;
    final msg = result.match<String?>((f) => f.message, (_) => null);
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(msg ?? 'تم الإلغاء')));
    ref
      ..invalidate(myOrdersProvider)
      ..invalidate(catalogProductsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(myOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('طلباتي'), backgroundColor: AppColors.cream),
      body: orders.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.taupe)),
        error: (e, _) => EmptyState(
          icon: Icons.wifi_off_outlined,
          title: 'تعذر التحميل',
          actionLabel: 'إعادة المحاولة',
          onAction: () => ref.invalidate(myOrdersProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'لا توجد طلبات بعد',
              subtitle: 'ابدأ تسوقك وستظهر طلباتك هنا',
            );
          }
          return RefreshIndicator(
            color: AppColors.taupe,
            onRefresh: () async {
              ref.invalidate(myOrdersProvider);
              await ref.read(myOrdersProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxxl),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) => _OrderCard(
                order: items[index],
                onCancel: items[index].canCancel
                    ? () => _cancel(context, ref, items[index])
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatefulWidget {
  const _OrderCard({required this.order, this.onCancel});
  final CustomerOrder order;
  final VoidCallback? onCancel;

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.divider, width: .8),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.storeName,
                          style: const TextStyle(
                            fontFamily: AppFonts.family, fontSize: 15,
                            fontWeight: FontWeight.w700, color: AppColors.charcoal),
                        ),
                      ),
                      OrderStatusChip(status: order.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'طلب #${order.id.substring(0, 6).toUpperCase()}  ·  ${formatDateTime(order.createdAt)}',
                    style: const TextStyle(fontFamily: AppFonts.family, fontSize: 11,
                        color: AppColors.mutedText),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${order.lines.fold(0, (s, l) => s + l.quantity)} قطعة',
                          style: const TextStyle(fontFamily: AppFonts.family, fontSize: 13,
                              color: AppColors.mutedText)),
                      Text(_fmt(order.total),
                          style: const TextStyle(fontFamily: AppFonts.family, fontSize: 16,
                              fontWeight: FontWeight.w700, color: AppColors.charcoal)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Expanded details
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in order.lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${line.quantity} × ${line.productName} (${line.color} / ${line.size})',
                              style: const TextStyle(fontFamily: AppFonts.family, fontSize: 13,
                                  color: AppColors.charcoal),
                            ),
                          ),
                          Text(_fmt(line.unitPrice * line.quantity),
                              style: const TextStyle(fontFamily: AppFonts.family, fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  const Divider(height: AppSpacing.lg),
                  _AmountRow('المنتجات', _fmt(order.subtotal)),
                  if (order.discount > 0)
                    _AmountRow('الخصم', '- ${_fmt(order.discount)}'),
                  _AmountRow('الشحن', _fmt(order.shippingFee)),
                  _AmountRow('الإجمالي', _fmt(order.total), bold: true),
                  _AmountRow(
                    'الدفع',
                    '${order.paymentMethod.label} · ${order.paymentStatus.label}',
                  ),
                  if (widget.onCancel != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: widget.onCancel,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                        ),
                        child: const Text('إلغاء الطلب',
                            style: TextStyle(fontFamily: AppFonts.family, fontSize: 14,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _fmt(double v) {
    final s = v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
    return '$s ج.م';
  }
}

Widget _AmountRow(String label, String value, {bool bold = false}) {
  final style = bold
      ? const TextStyle(fontFamily: AppFonts.family, fontSize: 15,
          fontWeight: FontWeight.w700, color: AppColors.charcoal)
      : const TextStyle(fontFamily: AppFonts.family, fontSize: 13, color: AppColors.mutedText);
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    ),
  );
}
