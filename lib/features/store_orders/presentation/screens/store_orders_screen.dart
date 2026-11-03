import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/core/utils/link_launcher.dart';
import 'package:zayyak/core/utils/phone_links.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:zayyak/features/products/presentation/providers/product_providers.dart';
import 'package:zayyak/features/reports/presentation/providers/reports_providers.dart';
import 'package:zayyak/features/store_orders/domain/entities/order_status_flow.dart';
import 'package:zayyak/features/store_orders/domain/entities/store_order.dart';
import 'package:zayyak/features/store_orders/domain/usecases/update_order_status.dart';
import 'package:zayyak/features/store_orders/presentation/providers/store_orders_providers.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

class StoreOrdersScreen extends ConsumerStatefulWidget {
  const StoreOrdersScreen({super.key});

  @override
  ConsumerState<StoreOrdersScreen> createState() => _StoreOrdersScreenState();
}

class _StoreOrdersScreenState extends ConsumerState<StoreOrdersScreen> {
  OrderStatus? _filter = OrderStatus.pending; // null = all

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changeStatus(StoreOrder order, OrderStatus status) async {
    final result = await ref.read(updateOrderStatusUseCaseProvider)(
      UpdateOrderStatusParams(orderId: order.id, status: status),
    );
    if (!mounted) return;

    final failure = result.match<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      _toast(failure.message);
      return;
    }
    _toast('تم تحديث حالة الطلب إلى "${status.label}"');
    ref
      ..invalidate(storeOrdersProvider)
      ..invalidate(salesReportProvider);
    // Cancelling gives the quantities back to the stock.
    if (status == OrderStatus.cancelled) ref.invalidate(storeProductsProvider);
  }

  Future<void> _confirmCancel(StoreOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الطلب'),
        content: Text(
          'سيتم إلغاء طلب ${order.customerName} وإرجاع الكميات للمخزون.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إلغاء الطلب'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _changeStatus(order, OrderStatus.cancelled);
  }

  Future<void> _open(Uri uri) async {
    final opened = await openExternal(uri);
    if (!opened && mounted) _toast('تعذر فتح التطبيق على هذا الجهاز');
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(storeOrdersProvider);
    final storeName = ref.watch(myStoreProvider).value?.name ?? 'المتجر';

    return Scaffold(
      appBar: AppBar(
        title: const Text('الطلبات'),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(storeOrdersProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                for (final status in OrderStatus.values) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(status.label),
                    selected: _filter == status,
                    onSelected: (_) => setState(() => _filter = status),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: orders.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error.toString()),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => ref.invalidate(storeOrdersProvider),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
              data: (all) {
                final items = _filter == null
                    ? all
                    : all.where((o) => o.status == _filter).toList();
                if (items.isEmpty) {
                  return const Center(child: Text('لا توجد طلبات هنا'));
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(storeOrdersProvider);
                    await ref.read(storeOrdersProvider.future);
                  },
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final order = items[index];
                          return _OrderCard(
                            order: order,
                            onAdvance: order.status.next == null
                                ? null
                                : () => _changeStatus(order, order.status.next!),
                            onCancel: order.status.isCancellableByStore
                                ? () => _confirmCancel(order)
                                : null,
                            onCall: () =>
                                _open(PhoneLinks.tel(order.customerPhone)),
                            onWhatsApp: () => _open(
                              PhoneLinks.whatsapp(
                                order.customerPhone,
                                message: 'مرحباً ${order.customerName}، '
                                    'بخصوص طلبك رقم #${order.id.substring(0, 6)} '
                                    'من $storeName',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

String _advanceLabel(OrderStatus next) => switch (next) {
      OrderStatus.confirmed => 'تأكيد الطلب',
      OrderStatus.shipped => 'تم الشحن',
      OrderStatus.delivered => 'تم التسليم',
      _ => next.label,
    };

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onAdvance,
    required this.onCancel,
    required this.onCall,
    required this.onWhatsApp,
  });

  final StoreOrder order;
  final VoidCallback? onAdvance;
  final VoidCallback? onCancel;
  final VoidCallback onCall;
  final VoidCallback onWhatsApp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = order.status.next;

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
                    order.customerName,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                OrderStatusChip(status: order.status),
              ],
            ),
            Text(
              'طلب #${order.id.substring(0, 6)} · '
              '${formatDateTime(order.createdAt)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 18),
                const SizedBox(width: 4),
                Expanded(child: Text('${order.city} - ${order.address}')),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 18),
                const SizedBox(width: 4),
                Text(order.customerPhone, textDirection: TextDirection.ltr),
                const Spacer(),
                IconButton(
                  tooltip: 'اتصال',
                  icon: const Icon(Icons.call_outlined),
                  onPressed: onCall,
                ),
                IconButton(
                  tooltip: 'واتساب',
                  icon: const Icon(Icons.chat_outlined),
                  onPressed: onWhatsApp,
                ),
              ],
            ),
            if (order.notes != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'ملاحظات: ${order.notes}',
                  style: theme.textTheme.bodySmall,
                ),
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
            _Amount(label: 'المنتجات', value: formatMoney(order.subtotal)),
            if (order.discount > 0)
              _Amount(
                label: 'الخصم',
                value: '- ${formatMoney(order.discount)}',
              ),
            _Amount(label: 'الشحن', value: formatMoney(order.shippingFee)),
            _Amount(
              label: 'الإجمالي',
              value: formatMoney(order.total),
              bold: true,
            ),
            _Amount(
              label: 'عمولة المنصة',
              value: formatMoney(order.commissionAmount),
              muted: true,
            ),
            if (next != null || onCancel != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (next != null)
                    Expanded(
                      child: FilledButton(
                        onPressed: onAdvance,
                        child: Text(_advanceLabel(next)),
                      ),
                    ),
                  if (next != null && onCancel != null)
                    const SizedBox(width: 8),
                  if (onCancel != null)
                    OutlinedButton(
                      onPressed: onCancel,
                      child: const Text('إلغاء'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.value,
    this.bold = false,
    this.muted = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = bold
        ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)
        : muted
            ? theme.textTheme.bodySmall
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
