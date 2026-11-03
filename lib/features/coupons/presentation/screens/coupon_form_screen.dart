import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon_draft.dart';
import 'package:zayyak/features/coupons/domain/entities/discount_type.dart';
import 'package:zayyak/features/coupons/presentation/providers/coupons_providers.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

/// Create (coupon == null) or edit a discount coupon.
class CouponFormScreen extends ConsumerStatefulWidget {
  const CouponFormScreen({this.coupon, super.key});

  final Coupon? coupon;

  @override
  ConsumerState<CouponFormScreen> createState() => _CouponFormScreenState();
}

class _CouponFormScreenState extends ConsumerState<CouponFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _code;
  late final TextEditingController _value;
  late final TextEditingController _minOrder;
  late final TextEditingController _maxUses;
  late DiscountType _type;
  DateTime? _expiresAt;
  late bool _isActive;
  bool _saving = false;

  bool get _isEdit => widget.coupon != null;

  @override
  void initState() {
    super.initState();
    final c = widget.coupon;
    _code = TextEditingController(text: c?.code ?? '');
    _value = TextEditingController(text: c == null ? '' : _plain(c.value));
    _minOrder = TextEditingController(
      text: c == null || c.minOrder == 0 ? '' : _plain(c.minOrder),
    );
    _maxUses = TextEditingController(text: c?.maxUses?.toString() ?? '');
    _type = c?.type ?? DiscountType.percent;
    _expiresAt = c?.expiresAt?.toLocal();
    _isActive = c?.isActive ?? true;
  }

  @override
  void dispose() {
    _code.dispose();
    _value.dispose();
    _minOrder.dispose();
    _maxUses.dispose();
    super.dispose();
  }

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  static double? _number(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiresAt ?? now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      // The coupon works through the end of the chosen day.
      setState(
        () => _expiresAt =
            DateTime(picked.year, picked.month, picked.day, 23, 59, 59),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final store = ref.read(myStoreProvider).value;
    if (store == null) return;

    final maxUsesText = _maxUses.text.trim();
    final draft = CouponDraft(
      id: widget.coupon?.id,
      storeId: store.id,
      code: _code.text.trim().toUpperCase(),
      type: _type,
      value: _number(_value.text)!,
      minOrder: _number(_minOrder.text) ?? 0,
      maxUses: maxUsesText.isEmpty ? null : int.parse(maxUsesText),
      expiresAt: _expiresAt,
      isActive: _isActive,
    );

    setState(() => _saving = true);
    final result = await ref.read(saveCouponUseCaseProvider)(draft);
    if (!mounted) return;
    setState(() => _saving = false);

    result.match<void>(
      (failure) => _toast(failure.message),
      (_) {
        ref.invalidate(storeCouponsProvider);
        _toast('تم حفظ الكوبون');
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPercent = _type == DiscountType.percent;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'تعديل الكوبون' : 'كوبون جديد')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('حفظ الكوبون'),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _code,
                  textDirection: TextDirection.ltr,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9_-]')),
                    _UpperCaseFormatter(),
                    LengthLimitingTextInputFormatter(20),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'كود الخصم',
                    helperText: 'حروف إنجليزية وأرقام (3 إلى 20 خانة)',
                  ),
                  validator: (v) => RegExp(r'^[A-Z0-9_-]{3,20}$')
                          .hasMatch((v ?? '').trim().toUpperCase())
                      ? null
                      : 'الكود من 3 إلى 20 حرفاً إنجليزياً أو رقماً',
                ),
                const SizedBox(height: 16),
                SegmentedButton<DiscountType>(
                  segments: const [
                    ButtonSegment(
                      value: DiscountType.percent,
                      label: Text('نسبة %'),
                    ),
                    ButtonSegment(
                      value: DiscountType.fixed,
                      label: Text('مبلغ ثابت'),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() => _type = s.first),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _value,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: isPercent
                        ? 'نسبة الخصم (%)'
                        : 'قيمة الخصم (ج.م)',
                  ),
                  validator: (v) {
                    final value = _number(v ?? '');
                    if (value == null || value <= 0) return 'أدخل قيمة صحيحة';
                    if (isPercent && value > 100) {
                      return 'النسبة لا تزيد عن 100';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _minOrder,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'الحد الأدنى للطلب (اختياري)',
                    helperText: 'يُحسب على قيمة منتجات متجرك في الطلب',
                  ),
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return null;
                    final value = _number(v!);
                    return (value == null || value < 0)
                        ? 'أدخل رقماً صحيحاً'
                        : null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _maxUses,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'أقصى عدد مرات الاستخدام (اختياري)',
                    helperText: 'اتركه فارغاً لعدد غير محدود',
                  ),
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return null;
                    final value = int.tryParse(v!);
                    return (value == null || value < 1)
                        ? 'يجب أن يكون 1 أو أكثر'
                        : null;
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_outlined),
                  title: Text(
                    _expiresAt == null
                        ? 'بدون تاريخ انتهاء'
                        : 'ينتهي في ${formatShortDate(_expiresAt!)}',
                  ),
                  trailing: _expiresAt == null
                      ? null
                      : IconButton(
                          tooltip: 'إزالة التاريخ',
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _expiresAt = null),
                        ),
                  onTap: _pickDate,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('فعّال'),
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
