import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/core/utils/link_launcher.dart';
import 'package:zayyak/core/utils/phone_links.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:zayyak/features/payments/domain/entities/payment_status.dart';
import 'package:zayyak/features/payments/domain/usecases/set_payment_status.dart';
import 'package:zayyak/features/payments/presentation/providers/payments_providers.dart';
import 'package:zayyak/features/payments/presentation/widgets/payment_status_chip.dart';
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
  OrderStatus? _filter = OrderStatus.pending;
  final _additionalOrders = <StoreOrder>[];
  bool _loadingMore = false;
  bool _hasMore = true;
  int _pageGeneration = 0;

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  void _resetAdditionalOrders() {
    _pageGeneration++;
    _additionalOrders.clear();
    _loadingMore = false;
    _hasMore = true;
  }

  Future<void> _loadMore(int offset) async {
    if (_loadingMore || !_hasMore) return;
    final filter = _filter;
    final generation = _pageGeneration;
    setState(() => _loadingMore = true);
    try {
      final nextPage = await ref.read(
        storeOrdersPageProvider((status: filter, offset: offset)).future,
      );
      if (!mounted || generation != _pageGeneration) return;
      setState(() {
        _additionalOrders.addAll(nextPage);
        _hasMore = nextPage.length == storeOrdersPageSize;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted || generation != _pageGeneration) return;
      setState(() {
        _loadingMore = false;
        _hasMore = false;
      });
      _toast(e.toString());
    }
  }

  Future<void> _changeOrderStatus(StoreOrder order, OrderStatus status) async {
    final result = await ref.read(updateOrderStatusUseCaseProvider)(
      UpdateOrderStatusParams(orderId: order.id, status: status),
    );
    if (!mounted) return;
    result.match((f) => _toast(f.message), (_) {
      _toast('تم تحديث حالة الطلب إلى "${status.label}"');
      ref
        ..invalidate(storeOrdersProvider)
        ..invalidate(storeOrdersPageProvider)
        ..invalidate(salesReportProvider);
      setState(_resetAdditionalOrders);
      if (status == OrderStatus.cancelled) {
        ref.invalidate(storeProductsProvider);
      }
    });
  }

  Future<void> _changePaymentStatus(
    StoreOrder order,
    PaymentStatus status,
  ) async {
    final result = await ref.read(setPaymentStatusUseCaseProvider)(
      SetPaymentStatusParams(orderId: order.id, status: status),
    );
    if (!mounted) return;
    result.match((f) => _toast(f.message), (_) {
      _toast('تم تحديث حالة الدفع إلى "${status.label}"');
      ref
        ..invalidate(storeOrdersProvider)
        ..invalidate(storeOrdersPageProvider);
      setState(_resetAdditionalOrders);
    });
  }

  Future<void> _confirmCancel(StoreOrder order) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إلغاء الطلب'),
        content: Text(
          'سيتم إلغاء طلب ${order.customerName} وإرجاع الكميات للمخزون.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('إلغاء الطلب'),
          ),
        ],
      ),
    );
    if (ok == true) await _changeOrderStatus(order, OrderStatus.cancelled);
  }

  Future<void> _open(Uri uri) async {
    final opened = await openExternal(uri);
    if (!opened && mounted) _toast('تعذر فتح التطبيق');
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(
      storeOrdersPageProvider((status: _filter, offset: 0)),
    );
    final all = orders.asData?.value ?? const <StoreOrder>[];
    final items = [...all, ..._additionalOrders];
    final loading = orders.isLoading && !orders.hasValue;
    final error = orders.hasError && !orders.hasValue ? orders.error : null;
    final hasMore = _hasMore && items.length >= storeOrdersPageSize;
    final storeName = ref.watch(myStoreProvider).value?.name ?? 'المتجر';

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('الطلبات'),
        backgroundColor: AppColors.cream,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(_resetAdditionalOrders);
              ref.invalidate(
                storeOrdersPageProvider((status: _filter, offset: 0)),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              children: [
                _chip('الكل', null),
                for (final s in OrderStatus.values) ...[
                  const SizedBox(width: 8),
                  _chip(s.label, s),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.taupe,
              onRefresh: () async {
                setState(_resetAdditionalOrders);
                ref.invalidate(
                  storeOrdersPageProvider((status: _filter, offset: 0)),
                );
                await ref.read(
                  storeOrdersPageProvider((status: _filter, offset: 0)).future,
                );
              },
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.extentAfter < 400 &&
                      hasMore &&
                      !_loadingMore &&
                      !loading &&
                      error == null) {
                    _loadMore(items.length);
                  }
                  return false;
                },
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: loading || error != null || items.isEmpty
                      ? 1
                      : items.length + (hasMore ? 1 : 0),
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) {
                    if (loading) {
                      return const SizedBox(
                        height: 240,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.taupe,
                          ),
                        ),
                      );
                    }
                    if (error != null) {
                      return SizedBox(
                        height: 240,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(error.toString()),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => ref.invalidate(
                                  storeOrdersPageProvider((
                                    status: _filter,
                                    offset: 0,
                                  )),
                                ),
                                child: const Text('إعادة المحاولة'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    if (items.isEmpty) {
                      return const SizedBox(
                        height: 240,
                        child: Center(child: Text('لا توجد طلبات هنا')),
                      );
                    }
                    if (i == items.length) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: _loadingMore
                              ? const CircularProgressIndicator(
                                  color: AppColors.taupe,
                                )
                              : const SizedBox.shrink(),
                        ),
                      );
                    }
                    final order = items[i];
                    return _OrderCard(
                      order: order,
                      onAdvance: order.status.next == null
                          ? null
                          : () => _changeOrderStatus(order, order.status.next!),
                      onCancel: order.status.isCancellableByStore
                          ? () => _confirmCancel(order)
                          : null,
                      onCall: () => _open(PhoneLinks.tel(order.customerPhone)),
                      onWhatsApp: () => _open(
                        PhoneLinks.whatsapp(
                          order.customerPhone,
                          message:
                              'مرحباً ${order.customerName}، بخصوص '
                              'طلبك رقم #${order.id.substring(0, 6)} '
                              'من $storeName',
                        ),
                      ),
                      onMarkPaid: order.status != OrderStatus.cancelled
                          ? () =>
                                _changePaymentStatus(order, PaymentStatus.paid)
                          : null,
                      onMarkUnpaid: order.status != OrderStatus.cancelled
                          ? () => _changePaymentStatus(
                              order,
                              PaymentStatus.pending,
                            )
                          : null,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, OrderStatus? value) {
    final selected = _filter == value;
    return GestureDetector(
      onTap: () => setState(() {
        _filter = value;
        _resetAdditionalOrders();
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.charcoal : AppColors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? AppColors.charcoal : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected ? AppColors.white : AppColors.charcoal,
          ),
        ),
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
    required this.onMarkPaid,
    required this.onMarkUnpaid,
  });

  final StoreOrder order;
  final VoidCallback? onAdvance;
  final VoidCallback? onCancel;
  final VoidCallback onCall;
  final VoidCallback onWhatsApp;
  final VoidCallback? onMarkPaid;
  final VoidCallback? onMarkUnpaid;

  @override
  Widget build(BuildContext context) {
    final next = order.status.next;

    final payStatus = order.paymentStatus;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.divider, width: .8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customerName,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                      Text(
                        'طلب #${order.id.substring(0, 6).toUpperCase()}'
                        '  ·  ${formatDateTime(order.createdAt)}',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                OrderStatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: 8),

            // Address
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: AppColors.mutedText,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${order.city} - ${order.address}',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
              ],
            ),

            // Phone + contact buttons
            Row(
              children: [
                const Icon(
                  Icons.phone_outlined,
                  size: 14,
                  color: AppColors.mutedText,
                ),
                const SizedBox(width: 4),
                Text(
                  order.customerPhone,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.mutedText,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'اتصال',
                  icon: const Icon(Icons.call_outlined, size: 18),
                  onPressed: onCall,
                  color: AppColors.taupe,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(6),
                ),
                IconButton(
                  tooltip: 'واتساب',
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  onPressed: onWhatsApp,
                  color: AppColors.success,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(6),
                ),
              ],
            ),

            if (order.notes != null)
              Text(
                'ملاحظات: ${order.notes}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  color: AppColors.mutedText,
                ),
              ),

            const Divider(height: AppSpacing.lg),

            // Items
            for (final line in order.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${line.quantity} × ${line.productName} '
                        '(${line.color} / ${line.size})',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ),
                    Text(
                      formatMoney(line.unitPrice * line.quantity),
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                    ),
                  ],
                ),
              ),

            const Divider(height: AppSpacing.lg),

            // Totals
            _Amount('المنتجات', formatMoney(order.subtotal)),
            if (order.discount > 0)
              _Amount('الخصم', '- ${formatMoney(order.discount)}'),
            _Amount('الشحن', formatMoney(order.shippingFee)),
            _Amount('الإجمالي', formatMoney(order.total), bold: true),
            _Amount(
              'العمولة',
              formatMoney(order.commissionAmount),
              muted: true,
            ),

            const Divider(height: AppSpacing.lg),

            // ── Payment section ───────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.payments_outlined,
                      size: 16,
                      color: AppColors.mutedText,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'الدفع عند الاستلام',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
                PaymentStatusChip(status: payStatus),
              ],
            ),
            if (onMarkPaid != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onMarkPaid,
                      icon: const Icon(Icons.check_circle_outline, size: 16),
                      label: const Text('تم استلام الدفع'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.success,
                        side: const BorderSide(color: AppColors.success),
                        textStyle: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // ── Order action buttons ──────────────────────────────────
            if (next != null || onCancel != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  if (next != null)
                    Expanded(
                      child: FilledButton(
                        onPressed: onAdvance,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.charcoal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                        ),
                        child: Text(
                          _advanceLabel(next),
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  if (next != null && onCancel != null)
                    const SizedBox(width: 8),
                  if (onCancel != null)
                    OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                      ),
                      child: const Text(
                        'إلغاء',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
  const _Amount(
    this.label,
    this.value, {
    this.bold = false,
    this.muted = false,
  });
  final String label, value;
  final bool bold, muted;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.charcoal,
          )
        : muted
        ? const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12,
            color: AppColors.mutedText,
          )
        : const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            color: AppColors.mutedText,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
