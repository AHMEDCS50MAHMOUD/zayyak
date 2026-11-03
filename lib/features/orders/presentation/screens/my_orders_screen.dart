import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/orders/domain/entities/customer_order.dart';
import 'package:zayyak/features/orders/presentation/providers/orders_providers.dart';
import 'package:zayyak/features/orders/presentation/widgets/order_status_chip.dart';

class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    CustomerOrder order,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الطلب'),
        content: Text('هل تريد إلغاء طلبك من ${order.storeName}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لا'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('نعم، إلغاء'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref.read(cancelOrderUseCaseProvider)(order.id);
    if (!context.mounted) return;
    final failure = result.match<String?>((f) => f.message, (_) => null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(failure ?? 'تم إلغاء الطلب')),
    );
    ref.invalidate(myOrdersProvider);
    if (failure == null) ref.invalidate(catalogProductsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(myOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلباتي'),
        leading: context.canPop()
            ? null
            : IconButton(
                icon: const Icon(Icons.home_outlined),
                onPressed: () => context.go(AppRoutes.home),
              ),
      ),
      body: orders.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error.toString()),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(myOrdersProvider),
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
                  Icon(Icons.receipt_long_outlined, size: 72),
                  SizedBox(height: 12),
                  Text('لا توجد طلبات بعد'),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(myOrdersProvider);
              await ref.read(myOrdersProvider.future);
            },
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _OrderCard(
                    order: items[index],
                    onCancel: () => _cancel(context, ref, items[index]),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onCancel});

  final CustomerOrder order;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.storeName,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                OrderStatusChip(status: order.status),
              ],
            ),
            Text(
              'طلب #${order.id.substring(0, 6)} · ${formatDateTime(order.createdAt)}',
              style: theme.textTheme.bodySmall,
            ),
            const Divider(height: 24),
            for (final line in order.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${line.quantity} × ${line.productName} '
                        '(${line.color} / ${line.size})',
                      ),
                    ),
                    Text(formatMoney(line.unitPrice * line.quantity)),
                  ],
                ),
              ),
            const Divider(height: 24),
            _AmountRow(label: 'المنتجات', value: formatMoney(order.subtotal)),
            if (order.discount > 0)
              _AmountRow(
                label: 'الخصم',
                value: '- ${formatMoney(order.discount)}',
              ),
            _AmountRow(label: 'الشحن', value: formatMoney(order.shippingFee)),
            _AmountRow(
              label: 'الإجمالي',
              value: formatMoney(order.total),
              bold: true,
            ),
            if (order.canCancel) ...[
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: OutlinedButton(
                  onPressed: onCancel,
                  child: const Text('إلغاء الطلب'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.bold)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
