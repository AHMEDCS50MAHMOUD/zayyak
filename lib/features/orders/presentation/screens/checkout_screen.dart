import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
import 'package:zayyak/features/addresses/presentation/widgets/address_picker.dart';
import 'package:zayyak/features/cart/presentation/providers/cart_providers.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/orders/domain/entities/order_line_request.dart';
import 'package:zayyak/features/orders/domain/usecases/place_order.dart';
import 'package:zayyak/features/orders/presentation/providers/orders_providers.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';
import 'package:zayyak/features/payments/presentation/widgets/payment_method_selector.dart';
import 'package:zayyak/shared/widgets/primary_button.dart';

/// Checkout: saved address (with GPS) + payment method + coupon + summary.
/// Prices, discounts, shipping and stock are decided by the server; the
/// numbers shown here are an estimate.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _notes = TextEditingController();
  final _couponInput = TextEditingController();
  final _coupons = <String>[];
  CustomerAddress? _address;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  bool _submitting = false;

  @override
  void dispose() {
    _notes.dispose();
    _couponInput.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _addCoupon() {
    final code = _couponInput.text.trim().toUpperCase();
    if (code.isEmpty || _coupons.contains(code)) return;
    setState(() => _coupons.add(code));
    _couponInput.clear();
  }

  Future<void> _submit() async {
    final address = _address;
    if (address == null) {
      _toast('اختر عنوان التوصيل أو أضف عنواناً جديداً');
      return;
    }
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    setState(() => _submitting = true);
    final result = await ref.read(placeOrderUseCaseProvider)(
      PlaceOrderParams(
        items: [
          for (final i in cart.items)
            OrderLineRequest(variantId: i.variantId, quantity: i.quantity),
        ],
        couponCodes: List.of(_coupons),
        name: address.fullName,
        phone: address.phone,
        address: address.fullDisplay,
        city: address.city,
        notes: _notes.text,
        paymentMethod: _paymentMethod,
        addressId: address.id,
      ),
    );
    if (!mounted) return;

    final failure = result.match<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      setState(() => _submitting = false);
      _toast(failure.message);
      return;
    }

    await ref.read(cartControllerProvider.notifier).clear();
    ref
      ..invalidate(myOrdersProvider)
      ..invalidate(catalogProductsProvider);
    if (!mounted) return;
    _toast('تم إرسال طلبك بنجاح');
    context.go(AppRoutes.orders);
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final stores = ref.watch(catalogStoresProvider).value ?? const [];
    final feeByStore = {for (final s in stores) s.id: s.shippingFee};
    final shipping = cart.byStore.keys
        .fold<double>(0, (sum, id) => sum + (feeByStore[id] ?? 0));

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('إتمام الطلب'),
        backgroundColor: AppColors.cream,
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          MediaQuery.of(context).padding.bottom + AppSpacing.md,
        ),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.divider, width: .8)),
        ),
        child: PrimaryButton(
          label: 'تأكيد الطلب · ${formatMoney(cart.subtotal + shipping)}',
          onPressed: (_submitting || cart.isEmpty) ? null : _submit,
          loading: _submitting,
        ),
      ),
      body: cart.isEmpty
          ? const Center(child: Text('سلتك فارغة'))
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                _Card(
                  child: AddressPicker(
                    selectedId: _address?.id,
                    onSelected: (a) => setState(() => _address = a),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Card(
                  child: PaymentMethodSelector(
                    selected: _paymentMethod,
                    onChanged: (m) => setState(() => _paymentMethod = m),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Card(
                  title: 'كود الخصم',
                  icon: Icons.local_offer_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponInput,
                              textCapitalization: TextCapitalization.characters,
                              textDirection: TextDirection.ltr,
                              onSubmitted: (_) => _addCoupon(),
                              style: const TextStyle(
                                fontFamily: AppFonts.family,
                                fontSize: 15,
                                letterSpacing: 1.5,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'مثال: SAVE10',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          OutlinedButton(
                            onPressed: _addCoupon,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(72, 52),
                            ),
                            child: const Text('إضافة'),
                          ),
                        ],
                      ),
                      if (_coupons.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              for (final code in _coupons)
                                InputChip(
                                  label: Text(code),
                                  onDeleted: () =>
                                      setState(() => _coupons.remove(code)),
                                ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 4),
                      const Text(
                        'الخصم يُحسب عند تأكيد الطلب ويظهر في صفحة "طلباتي"',
                        style: TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 11,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Card(
                  title: 'ملاحظات للمحل',
                  icon: Icons.sticky_note_2_outlined,
                  child: TextField(
                    controller: _notes,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'اختياري',
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Card(
                  title: 'ملخص الطلب',
                  icon: Icons.receipt_long_outlined,
                  child: Column(
                    children: [
                      for (final entry in cart.byStore.entries) ...[
                        _Row(
                          '${entry.value.first.storeName} · '
                          '${entry.value.fold(0, (s, i) => s + i.quantity)} قطعة',
                          formatMoney(
                            entry.value.fold(0.0, (s, i) => s + i.lineTotal),
                          ),
                        ),
                        _Row(
                          'الشحن',
                          (feeByStore[entry.key] ?? 0) == 0
                              ? 'مجاني'
                              : formatMoney(feeByStore[entry.key]!),
                          muted: true,
                        ),
                        const Divider(height: AppSpacing.lg),
                      ],
                      _Row(
                        'الإجمالي المتوقع',
                        formatMoney(cart.subtotal + shipping),
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'سيتواصل معك كل محل لتأكيد الطلب. السعر النهائي يحسبه النظام.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 11,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.title, this.icon});

  final Widget child;
  final String? title;
  final IconData? icon;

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
          if (title != null) ...[
            Row(
              children: [
                Icon(icon, size: 18, color: AppColors.taupe),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  title!,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          child,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.bold = false, this.muted = false});

  final String label;
  final String value;
  final bool bold;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppFonts.family,
      fontSize: bold ? 15 : 13,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: bold
          ? AppColors.charcoal
          : muted
              ? AppColors.lightText
              : AppColors.mutedText,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
