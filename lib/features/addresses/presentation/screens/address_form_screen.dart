import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/validators.dart';
import 'package:zayyak/features/addresses/domain/entities/address_draft.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
import 'package:zayyak/features/addresses/presentation/providers/addresses_providers.dart';
import 'package:zayyak/features/addresses/presentation/widgets/gps_picker_button.dart';
import 'package:zayyak/shared/widgets/primary_button.dart';

class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({this.address, super.key});

  /// null = new address
  final CustomerAddress? address;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _label;
  late final TextEditingController _fullName;
  late final TextEditingController _phone;
  late final TextEditingController _city;
  late final TextEditingController _area;
  late final TextEditingController _street;
  late final TextEditingController _building;
  late final TextEditingController _floor;
  late final TextEditingController _apartment;
  late final TextEditingController _notes;
  late bool _isDefault;
  double? _lat;
  double? _lng;
  bool _saving = false;

  bool get _isEdit => widget.address != null;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _label     = TextEditingController(text: a?.label ?? 'المنزل');
    _fullName  = TextEditingController(text: a?.fullName ?? '');
    _phone     = TextEditingController(text: a?.phone ?? '');
    _city      = TextEditingController(text: a?.city ?? '');
    _area      = TextEditingController(text: a?.area ?? '');
    _street    = TextEditingController(text: a?.street ?? '');
    _building  = TextEditingController(text: a?.building ?? '');
    _floor     = TextEditingController(text: a?.floor ?? '');
    _apartment = TextEditingController(text: a?.apartment ?? '');
    _notes     = TextEditingController(text: a?.notes ?? '');
    _isDefault = a?.isDefault ?? false;
    _lat       = a?.lat;
    _lng       = a?.lng;
  }

  @override
  void dispose() {
    for (final c in [
      _label, _fullName, _phone, _city, _area, _street,
      _building, _floor, _apartment, _notes,
    ]) c.dispose();
    super.dispose();
  }

  void _toast(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final draft = AddressDraft(
      id:        widget.address?.id,
      label:     _label.text.trim(),
      fullName:  _fullName.text.trim(),
      phone:     _phone.text.trim(),
      city:      _city.text.trim(),
      area:      _area.text.trim().isEmpty ? null : _area.text.trim(),
      street:    _street.text.trim(),
      building:  _building.text.trim().isEmpty ? null : _building.text.trim(),
      floor:     _floor.text.trim().isEmpty ? null : _floor.text.trim(),
      apartment: _apartment.text.trim().isEmpty ? null : _apartment.text.trim(),
      notes:     _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      lat:       _lat,
      lng:       _lng,
      isDefault: _isDefault,
    );

    final result = await ref.read(saveAddressUseCaseProvider)(draft);
    if (!mounted) return;
    setState(() => _saving = false);

    result.match(
      (failure) => _toast(failure.message),
      (_) {
        ref.invalidate(myAddressesProvider);
        _toast('تم حفظ العنوان');
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text(_isEdit ? 'تعديل العنوان' : 'عنوان جديد'),
        backgroundColor: AppColors.cream,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PrimaryButton(
            label: 'حفظ العنوان',
            onPressed: _saving ? null : _save,
            loading: _saving,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // Label chips
            const Text('نوع العنوان',
                style: TextStyle(fontFamily: AppFonts.family, fontSize: 14,
                    fontWeight: FontWeight.w600, color: AppColors.charcoal)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['المنزل', 'العمل', 'عنوان آخر'].map((l) {
                final sel = _label.text == l;
                return ChoiceChip(
                  label: Text(l),
                  selected: sel,
                  onSelected: (_) => setState(() => _label.text = l),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // GPS picker
            GpsPickerButton(
              lat: _lat,
              lng: _lng,
              onLocationPicked: (lat, lng) =>
                  setState(() { _lat = lat; _lng = lng; }),
              onCleared: () => setState(() { _lat = null; _lng = null; }),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Form fields
            _Field(controller: _fullName, label: 'الاسم بالكامل',
                action: TextInputAction.next,
                validator: (v) => Validators.required(v, 'الاسم')),
            _Field(controller: _phone, label: 'رقم الموبايل',
                action: TextInputAction.next,
                keyboard: TextInputType.phone,
                direction: TextDirection.ltr,
                validator: Validators.egyptianPhone),
            _Field(controller: _city, label: 'المحافظة / المدينة',
                action: TextInputAction.next,
                validator: (v) => Validators.required(v, 'المدينة')),
            _Field(controller: _area, label: 'الحي / المنطقة (اختياري)',
                action: TextInputAction.next),
            _Field(controller: _street, label: 'الشارع',
                action: TextInputAction.next,
                validator: (v) => Validators.required(v, 'الشارع')),
            Row(children: [
              Expanded(child: _Field(controller: _building,
                  label: 'رقم المبنى', action: TextInputAction.next)),
              const SizedBox(width: 8),
              Expanded(child: _Field(controller: _floor,
                  label: 'الدور', action: TextInputAction.next)),
              const SizedBox(width: 8),
              Expanded(child: _Field(controller: _apartment,
                  label: 'الشقة', action: TextInputAction.next)),
            ]),
            _Field(controller: _notes, label: 'ملاحظات للمندوب (اختياري)',
                action: TextInputAction.done, maxLines: 2),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تعيين كعنوان افتراضي',
                  style: TextStyle(fontFamily: AppFonts.family, fontSize: 14)),
              value: _isDefault,
              onChanged: (v) => setState(() => _isDefault = v),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.action,
    this.validator,
    this.keyboard,
    this.direction,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final TextInputAction action;
  final String? Function(String?)? validator;
  final TextInputType? keyboard;
  final TextDirection? direction;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        controller: controller,
        textInputAction: action,
        keyboardType: keyboard,
        textDirection: direction,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(fontFamily: AppFonts.family, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.white,
          labelStyle: const TextStyle(fontFamily: AppFonts.family, fontSize: 13,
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
    );
  }
}
