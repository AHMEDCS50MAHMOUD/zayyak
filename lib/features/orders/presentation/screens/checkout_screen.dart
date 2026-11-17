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
import 'package:zayyak/features/orders/domain/entities/order_line_request.dart';
import 'package:zayyak/features/orders/domain/usecases/place_order.dart';
import 'package:zayyak/features/orders/presentation/providers/orders_providers.dart';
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
  final _city    = TextEditingController();
  final _address = TextEditingController();
  final _notes   = TextEditingController();
  final _couponInput = TextEditingController();
  final _coupons     = <String>[];
  bool _submitting   = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).value;
    _name  = TextEditingController(text: user?.fullName ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose(); _phone.dispose();
    _city.dispose(); _address.dispose();
    _notes.dispose(); _couponInput.dispose();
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

    final result = await ref.read(placeOrderUseCaseProvider)(
      PlaceOrderParams(
        items: [
          for (final i in cart.items)
            OrderLineRequest(variantId: i.variantId, quantity: i.quantity),
        ],
        couponCodes: List.of(_coupons),
        name:    _name.text,
        phone:   _phone.text,
        address: _address.text,
        city:    _city.text,
        notes:   _notes.text,
      ),
    );
    if (!mounted) return;

    final failure = result.match<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
      return;
    }

    await ref.read(cartControllerProvider.notifier).clear();
    ref
      ..invalidate(myOrdersProvider)
      ..invalidate(catalogProductsProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إرسال طلبك بنجاح ✓')),
    );
    context.go(AppRoutes.orders);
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
        title: const Text('إتمام الطلب'),
        backgroundColor: AppColors.cream,
      ),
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
          label: 'تأكيد الطلب · ${formatMoney(cart.subtotal + shipping)}',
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
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 15,
                      color: AppColors.charcoal),
                  decoration: InputDecoration(
                    labelText: 'العنوان بالتفصيل',
                    filled: true,
                    fillColor: AppColors.surface,
                    labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14,
                        color: AppColors.mutedText),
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
                      borderSide: const BorderSide(color: AppColors.taupe, width: 1.5),
                    ),
                  ),
                  validator: (v) => Validators.required(v, 'العنوان'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _notes,
                  maxLines: 2,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 15,
                      color: AppColors.charcoal),
                  decoration: InputDecoration(
                    labelText: 'ملاحظات (اختياري)',
                    filled: true,
                    fillColor: AppColors.surface,
                    labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14,
                        color: AppColors.mutedText),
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
                      borderSide: const BorderSide(color: AppColors.taupe, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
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
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 15,
                            color: AppColors.charcoal, letterSpacing: 1.5),
                        onFieldSubmitted: (_) => _addCoupon(),
                        decoration: InputDecoration(
                          hintText: 'مثال: SAVE10',
                          hintStyle: const TextStyle(fontFamily: 'Cairo',
                              fontSize: 14, color: AppColors.mutedText,
                              letterSpacing: 0),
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
                            borderSide: const BorderSide(color: AppColors.taupe, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md, vertical: AppSpacing.md),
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
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      child: const Text('إضافة',
                          style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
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
                              style: const TextStyle(fontFamily: 'Cairo',
                                  fontSize: 12, letterSpacing: .5)),
                          backgroundColor: AppColors.taupe.withValues(alpha: 0.1),
                          side: BorderSide.none,
                          deleteIcon: const Icon(Icons.close_rounded, size: 16),
                          onDeleted: () => setState(() => _coupons.remove(code)),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 4),
                const Text(
                  'الخصم يظهر في صفحة "طلباتي" بعد التأكيد',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 11,
                      color: AppColors.mutedText),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'ملخص الطلب',
              icon: Icons.receipt_long_outlined,
              children: [
                for (final entry in cart.byStore.entries) ...[
                  Row(
                    children: [
                      const Icon(Icons.storefront_outlined, size: 14,
                          color: AppColors.taupe),
                      const SizedBox(width: 4),
                      Text(
                        entry.value.first.storeName,
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
                            fontWeight: FontWeight.w600, color: AppColors.charcoal),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final item in entry.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.quantity}× ${item.productName} (${item.color} / ${item.size})',
                              style: const TextStyle(fontFamily: 'Cairo',
                                  fontSize: 12, color: AppColors.mutedText),
                            ),
                          ),
                          Text(
                            formatMoney(item.lineTotal),
                            style: const TextStyle(fontFamily: 'Cairo',
                                fontSize: 12, color: AppColors.charcoal),
                          ),
                        ],
                      ),
                    ),
                  _OrderSummaryRow(
                    'شحن ${entry.value.first.storeName}',
                    formatMoney(feeMap[entry.key] ?? 0),
                  ),
                  const Divider(height: AppSpacing.lg),
                ],
                _OrderSummaryRow('إجمالي المنتجات', formatMoney(cart.subtotal)),
                _OrderSummaryRow('الشحن', formatMoney(shipping)),
                const Divider(height: AppSpacing.sm),
                _OrderSummaryRow(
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

Widget _OrderSummaryRow(String label, String value, {bool bold = false}) {
  final style = bold
      ? const TextStyle(fontFamily: 'Cairo', fontSize: 15,
          fontWeight: FontWeight.w700, color: AppColors.charcoal)
      : const TextStyle(fontFamily: 'Cairo', fontSize: 13,
          color: AppColors.mutedText);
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
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.taupe),
              const SizedBox(width: AppSpacing.sm),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}
