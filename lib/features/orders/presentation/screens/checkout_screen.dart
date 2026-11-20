import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/core/utils/validators.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/auth/presentation/widgets/auth_input.dart';
import 'package:zayyak/features/cart/presentation/providers/cart_providers.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/orders/presentation/providers/orders_providers.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';
import 'package:zayyak/features/payments/presentation/widgets/payment_method_selector.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/shared/widgets/primary_button.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey     = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  final _city        = TextEditingController();
  final _address     = TextEditingController();
  final _notes       = TextEditingController();
  final _couponInput = TextEditingController();
  final _coupons     = <String>[];
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  bool _submitting   = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).value;
    _name  = TextEditingController(text: user?.fullName ?? '');
    _phone = TextEditingController(text: user?.phone    ?? '');
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _city, _address, _notes, _couponInput]) {
      c.dispose();
    }
    super.dispose();
  }

  void _addCoupon() {
    final code = _couponInput.text.trim().toUpperCase();
    if (code.isEmpty || _coupons.contains(code)) return;
    setState(() => _coupons.add(code));
    _couponInput.clear();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;
    setState(() => _submitting = true);

    // Use place_order_v2 which accepts payment_method
    final client = ref.read(supabaseClientProvider);
    try {
      final checkoutId = await client.rpc<dynamic>(
        'place_order_v2',
        params: {
          'p_items': [
            for (final i in cart.items)
              {'variant_id': i.variantId, 'quantity': i.quantity},
          ],
          'p_coupon_codes':   _coupons,
          'p_name':           _name.text.trim(),
          'p_phone':          _phone.text.trim(),
          'p_address':        _address.text.trim(),
          'p_city':           _city.text.trim(),
          'p_notes':          _notes.text.trim().isEmpty
              ? null
              : _notes.text.trim(),
          'p_payment_method': _paymentMethod.dbValue,
        },
      );
      if (!mounted) return;
      await ref.read(cartControllerProvider.notifier).clear();
      ref
        ..invalidate(myOrdersProvider)
        ..invalidate(catalogProductsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال طلبك بنجاح ✓')),
      );
      context.go(AppRoutes.orders);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart    = ref.watch(cartProvider);
    final stores  = ref.watch(catalogStoresProvider).value ?? const [];
    final feeMap  = {for (final s in stores) s.id: s.shippingFee};
    final shipping = cart.byStore.keys
        .fold<double>(0, (sum, id) => sum + (feeMap[id] ?? 0));

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
          title: const Text('إتمام الطلب'), backgroundColor: AppColors.cream),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg,
          MediaQuery.of(context).padding.bottom + AppSpacing.md,
        ),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.divider, width: .8)),
        ),
        child: PrimaryButton(
          label:
              'تأكيد الطلب · ${formatMoney(cart.subtotal + shipping)}',
          onPressed: (_submitting || cart.isEmpty) ? null : _submit,
          loading: _submitting,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            _SectionCard(
              title: 'بيانات التوصيل',
              icon: Icons.location_on_outlined,
              children: [
                AuthInput(
                  controller: _name,
                  label: 'الاسم بالكامل',
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, 'الاسم'),
                ),
                const SizedBox(height: AppSpacing.md),
                AuthInput(
                  controller: _phone,
                  label: 'رقم الموبايل',
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  textInputAction: TextInputAction.next,
                  validator: Validators.egyptianPhone,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthInput(
                  controller: _city,
                  label: 'المدينة',
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, 'المدينة'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _address,
                  maxLines: 2,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 15),
                  decoration: InputDecoration(
                    labelText: 'العنوان بالتفصيل',
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(
                          color: AppColors.taupe, width: 1.5),
                    ),
                  ),
                  validator: (v) => Validators.required(v, 'العنوان'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _notes,
                  maxLines: 2,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 15),
                  decoration: InputDecoration(
                    labelText: 'ملاحظات (اختياري)',
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(
                          color: AppColors.taupe, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Payment Method ──────────────────────────────────────────
            _SectionCard(
              title: '',
              icon: Icons.payment_outlined,
              children: [
                PaymentMethodSelector(
                  selected: _paymentMethod,
                  onChanged: (m) => setState(() => _paymentMethod = m),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Coupon ──────────────────────────────────────────────────
            _SectionCard(
              title: 'كود الخصم',
              icon: Icons.local_offer_outlined,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _couponInput,
                        textCapitalization: TextCapitalization.characters,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 15,
                            letterSpacing: 1.5),
                        onFieldSubmitted: (_) => _addCoupon(),
                        decoration: InputDecoration(
                          hintText: 'مثال: SAVE10',
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                            borderSide: const BorderSide(
                                color: AppColors.taupe, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.md),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: _addCoupon,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(72, 52),
                        side: const BorderSide(color: AppColors.taupe),
                        foregroundColor: AppColors.taupe,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      child: const Text('إضافة',
                          style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
                if (_coupons.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final code in _coupons)
                        Chip(
                          label: Text(code,
                              style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  letterSpacing: .5)),
                          backgroundColor:
                              AppColors.taupe.withValues(alpha: 0.1),
                          side: BorderSide.none,
                          onDeleted: () =>
                              setState(() => _coupons.remove(code)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Summary ─────────────────────────────────────────────────
            _SectionCard(
              title: 'ملخص الطلب',
              icon: Icons.receipt_long_outlined,
              children: [
                for (final entry in cart.byStore.entries) ...[
                  Row(
                    children: [
                      const Icon(Icons.storefront_outlined,
                          size: 14, color: AppColors.taupe),
                      const SizedBox(width: 4),
                      Text(entry.value.first.storeName,
                          style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (final item in entry.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(
                                  '${item.quantity}× ${item.productName} '
                                  '(${item.color} / ${item.size})',
                                  style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 12,
                                      color: AppColors.mutedText))),
                          Text(formatMoney(item.lineTotal),
                              style: const TextStyle(
                                  fontFamily: 'Cairo', fontSize: 12)),
                        ],
                      ),
                    ),
                  _SummaryRow('شحن', formatMoney(feeMap[entry.key] ?? 0)),
                  const Divider(height: AppSpacing.lg),
                ],
                _SummaryRow('إجمالي المنتجات', formatMoney(cart.subtotal)),
                _SummaryRow('الشحن', formatMoney(shipping)),
                const Divider(height: AppSpacing.sm),
                _SummaryRow(
                  'الإجمالي',
                  formatMoney(cart.subtotal + shipping),
                  bold: true,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }
}

Widget _SummaryRow(String label, String value, {bool bold = false}) {
  final style = bold
      ? const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.charcoal)
      : const TextStyle(
          fontFamily: 'Cairo', fontSize: 13, color: AppColors.mutedText);
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    ),
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;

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
          if (title.isNotEmpty) ...[
            Row(
              children: [
                Icon(icon, size: 18, color: AppColors.taupe),
                const SizedBox(width: AppSpacing.sm),
                Text(title,
                    style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          ...children,
        ],
      ),
    );
  }
}

