import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/core/utils/validators.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/cart/presentation/providers/cart_providers.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/orders/domain/entities/order_line_request.dart';
import 'package:zayyak/features/orders/domain/usecases/place_order.dart';
import 'package:zayyak/features/orders/presentation/providers/orders_providers.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _notes = TextEditingController();
  final _couponInput = TextEditingController();
  final _coupons = <String>[];
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).value;
    _name = TextEditingController(text: user?.fullName ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _city.dispose();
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
    if (code.isEmpty) return;
    if (!_coupons.contains(code)) setState(() => _coupons.add(code));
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
        name: _name.text,
        phone: _phone.text,
        address: _address.text,
        city: _city.text,
        notes: _notes.text,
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
    final shippingByStore = {for (final s in stores) s.id: s.shippingFee};

    var shippingTotal = 0.0;
    for (final storeId in cart.byStore.keys) {
      shippingTotal += shippingByStore[storeId] ?? 0;
    }
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الطلب')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: (_submitting || cart.isEmpty) ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    'تأكيد الطلب · ${formatMoney(cart.subtotal + shippingTotal)}',
                  ),
          ),
        ),
      ),
      body: cart.isEmpty
          ? const Center(child: Text('سلتك فارغة'))
          : Form(
              key: _formKey,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text('بيانات التوصيل', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        decoration:
                            const InputDecoration(labelText: 'الاسم بالكامل'),
                        validator: (v) => Validators.required(v, 'الاسم'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        textInputAction: TextInputAction.next,
                        decoration:
                            const InputDecoration(labelText: 'رقم الموبايل'),
                        validator: Validators.egyptianPhone,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _city,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'المدينة'),
                        validator: (v) => Validators.required(v, 'المدينة'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _address,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'العنوان بالتفصيل',
                        ),
                        validator: (v) => Validators.required(v, 'العنوان'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notes,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'ملاحظات (اختياري)',
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('كود الخصم', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponInput,
                              textCapitalization: TextCapitalization.characters,
                              textDirection: TextDirection.ltr,
                              onSubmitted: (_) => _addCoupon(),
                              decoration: const InputDecoration(
                                hintText: 'أدخل الكود',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.tonal(
                            onPressed: _addCoupon,
                            child: const Text('إضافة'),
                          ),
                        ],
                      ),
                      if (_coupons.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 8,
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
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'يُحسب الخصم عند تأكيد الطلب ويظهر في صفحة طلباتي.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('ملخص الطلب', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      for (final entry in cart.byStore.entries)
                        _StoreSummary(
                          storeName: entry.value.first.storeName,
                          subtotal: entry.value
                              .fold(0.0, (sum, i) => sum + i.lineTotal),
                          shipping: shippingByStore[entry.key] ?? 0,
                          itemCount: entry.value
                              .fold(0, (sum, i) => sum + i.quantity),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        'سيتواصل معك كل محل لتأكيد الطلب وتفاصيل الدفع.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _StoreSummary extends StatelessWidget {
  const _StoreSummary({
    required this.storeName,
    required this.subtotal,
    required this.shipping,
    required this.itemCount,
  });

  final String storeName;
  final double subtotal;
  final double shipping;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$storeName · $itemCount قطعة',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text('المنتجات'), Text(formatMoney(subtotal))],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الشحن'),
                Text(shipping == 0 ? 'مجاني' : formatMoney(shipping)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
