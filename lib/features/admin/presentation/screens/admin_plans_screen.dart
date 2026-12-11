import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan.dart';
import 'package:zayyak/features/subscriptions/domain/entities/plan_draft.dart';
import 'package:zayyak/features/subscriptions/domain/usecases/set_plan_active.dart';
import 'package:zayyak/features/subscriptions/presentation/providers/plans_admin_providers.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';
import 'package:zayyak/shared/widgets/primary_button.dart';

/// Admin: create, edit, activate and deactivate subscription plans.
class AdminPlansScreen extends ConsumerWidget {
  const AdminPlansScreen({super.key});

  Future<void> _toggle(BuildContext context, WidgetRef ref, Plan plan) async {
    final result = await ref.read(setPlanActiveUseCaseProvider)(
      SetPlanActiveParams(planId: plan.id, isActive: !plan.isActive),
    );
    if (!context.mounted) return;
    result.match<void>(
      (failure) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => refreshPlanLists(ref),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(adminAllPlansProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('الباقات'),
        backgroundColor: AppColors.cream,
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(adminAllPlansProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.white,
        onPressed: () => showPlanForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'باقة جديدة',
          style: TextStyle(fontFamily: AppFonts.family, fontWeight: FontWeight.w600),
        ),
      ),
      body: plans.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.taupe),
        ),
        error: (error, _) => EmptyState(
          icon: Icons.wifi_off_outlined,
          title: 'تعذر التحميل',
          subtitle: error.toString(),
          actionLabel: 'إعادة المحاولة',
          onAction: () => ref.invalidate(adminAllPlansProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.workspace_premium_outlined,
              title: 'لا توجد باقات',
              subtitle: 'أنشئ أول باقة ليختارها المحلات',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              100,
            ),
            itemCount: items.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              if (index == items.length) return const _Note();
              final plan = items[index];
              return _PlanCard(
                plan: plan,
                onEdit: () => showPlanForm(context, plan: plan),
                onToggle: () => _toggle(context, ref, plan),
              );
            },
          );
        },
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'الباقة الموقوفة لا تظهر عند قبول محل جديد، لكن المحلات المشتركة فيها '
      'تفضل شغّالة. لا يمكن حذف باقة لأن اشتراكات سابقة مرتبطة بها.',
      style: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 12,
        color: AppColors.mutedText,
        height: 1.6,
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.onEdit,
    required this.onToggle,
  });

  final Plan plan;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final commission = plan.commissionPercent == 0
        ? 'بدون عمولة على الطلبات'
        : 'عمولة ${_trim(plan.commissionPercent)}% من كل طلب';

    return Opacity(
      opacity: plan.isActive ? 1 : 0.6,
      child: Container(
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
                Expanded(
                  child: Text(
                    plan.name,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
                Switch(value: plan.isActive, onChanged: (_) => onToggle()),
              ],
            ),
            Text(
              '${formatMoney(plan.monthlyPrice)} / شهر',
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.taupe,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              commission,
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 12,
                color: AppColors.mutedText,
              ),
            ),
            if (plan.description != null && plan.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  plan.description!,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 13,
                    color: AppColors.charcoal,
                    height: 1.5,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text(
                  plan.isActive ? 'مفعّلة' : 'موقوفة',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        plan.isActive ? AppColors.success : AppColors.mutedText,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('تعديل'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _trim(double v) => v == v.roundToDouble() ? v.toInt().toString() : '$v';

/// Bottom sheet to create ([plan] == null) or edit a plan.
Future<void> showPlanForm(BuildContext context, {Plan? plan}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusXl),
      ),
    ),
    builder: (_) => _PlanForm(plan: plan),
  );
}

class _PlanForm extends ConsumerStatefulWidget {
  const _PlanForm({this.plan});

  final Plan? plan;

  @override
  ConsumerState<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends ConsumerState<_PlanForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _commission;
  late final TextEditingController _description;
  late final TextEditingController _sort;
  late bool _isActive;
  bool _saving = false;

  bool get _isEdit => widget.plan != null;

  @override
  void initState() {
    super.initState();
    final p = widget.plan;
    _name = TextEditingController(text: p?.name ?? '');
    _price = TextEditingController(text: p == null ? '' : _trim(p.monthlyPrice));
    _commission = TextEditingController(
      text: p == null ? '0' : _trim(p.commissionPercent),
    );
    _description = TextEditingController(text: p?.description ?? '');
    _sort = TextEditingController(text: '${p?.sortOrder ?? 0}');
    _isActive = p?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _commission.dispose();
    _description.dispose();
    _sort.dispose();
    super.dispose();
  }

  static double? _number(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final description = _description.text.trim();
    final draft = PlanDraft(
      id: widget.plan?.id,
      name: _name.text.trim(),
      monthlyPrice: _number(_price.text)!,
      commissionPercent: _number(_commission.text) ?? 0,
      description: description.isEmpty ? null : description,
      sortOrder: int.tryParse(_sort.text.trim()) ?? 0,
      isActive: _isActive,
    );

    final result = await ref.read(savePlanUseCaseProvider)(draft);
    if (!mounted) return;
    setState(() => _saving = false);

    result.match<void>(
      (failure) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message))),
      (_) {
        refreshPlanLists(ref);
        Navigator.pop(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تم حفظ الباقة')));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEdit ? 'تعديل الباقة' : 'باقة جديدة',
                style: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _name,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'اسم الباقة'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'اكتب اسم الباقة' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _price,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'السعر الشهري (ج.م)',
                  helperText: 'التغيير يظهر للمشتركين الحاليين عند تجديدهم',
                ),
                validator: (v) {
                  final value = _number(v ?? '');
                  return (value == null || value < 0)
                      ? 'أدخل سعراً صحيحاً'
                      : null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _commission,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'عمولة الطلبات (%)',
                  helperText: 'اكتب 0 لباقة بدون عمولة على الطلبات',
                ),
                validator: (v) {
                  if ((v ?? '').trim().isEmpty) return null;
                  final value = _number(v!);
                  return (value == null || value < 0 || value > 100)
                      ? 'النسبة من 0 إلى 100'
                      : null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _description,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'وصف الباقة (اختياري)',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _sort,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'الترتيب',
                  helperText: 'الأصغر يظهر أولاً',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('مفعّلة'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: 'حفظ الباقة',
                onPressed: _saving ? null : _save,
                loading: _saving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
