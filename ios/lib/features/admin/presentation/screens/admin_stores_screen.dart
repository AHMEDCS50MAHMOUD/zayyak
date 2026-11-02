import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/admin/domain/entities/admin_store.dart';
import 'package:zayyak/features/admin/domain/entities/plan.dart';
import 'package:zayyak/features/admin/domain/usecases/approve_store.dart';
import 'package:zayyak/features/admin/domain/usecases/set_store_status.dart';
import 'package:zayyak/features/admin/presentation/providers/admin_providers.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';
import 'package:zayyak/features/stores/presentation/widgets/store_status_chip.dart';

class AdminStoresScreen extends ConsumerStatefulWidget {
  const AdminStoresScreen({super.key});

  @override
  ConsumerState<AdminStoresScreen> createState() => _AdminStoresScreenState();
}

class _AdminStoresScreenState extends ConsumerState<AdminStoresScreen> {
  StoreStatus? _filter = StoreStatus.pending; // null = all

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _run(
    Future<Either<Failure, Unit>> Function() action,
    String successMessage,
  ) async {
    final result = await action();
    if (!mounted) return;
    result.match<void>(
      (failure) => _toast(failure.message),
      (_) {
        _toast(successMessage);
        ref
          ..invalidate(adminStoresProvider)
          ..invalidate(adminOverviewProvider);
      },
    );
  }

  Future<void> _approve(AdminStore item) async {
    final List<Plan> plans;
    try {
      plans = await ref.read(plansProvider.future);
    } on Object catch (e) {
      _toast(e.toString());
      return;
    }
    if (!mounted) return;
    if (plans.isEmpty) {
      _toast('لا توجد باقات، أضف باقة أولاً');
      return;
    }

    final plan = await showDialog<Plan>(
      context: context,
      builder: (_) => _PlanPickerDialog(plans: plans),
    );
    if (plan == null) return;

    await _run(
      () => ref.read(approveStoreUseCaseProvider)(
        ApproveStoreParams(storeId: item.store.id, planId: plan.id),
      ),
      'تم قبول المحل وتفعيل فترة تجريبية',
    );
  }

  Future<void> _setStatus(
    AdminStore item,
    StoreStatus status,
    String successMessage,
  ) {
    return _run(
      () => ref.read(setStoreStatusUseCaseProvider)(
        SetStoreStatusParams(storeId: item.store.id, status: status),
      ),
      successMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final stores = ref.watch(adminStoresProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة المحلات'),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(adminStoresProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(
            selected: _filter,
            onChanged: (value) => setState(() => _filter = value),
          ),
          Expanded(
            child: stores.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error.toString()),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => ref.invalidate(adminStoresProvider),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
              data: (all) {
                final items = _filter == null
                    ? all
                    : all.where((s) => s.store.status == _filter).toList();
                if (items.isEmpty) {
                  return const Center(child: Text('لا توجد محلات هنا'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _StoreCard(
                      item: item,
                      onApprove: () => _approve(item),
                      onReject: () => _setStatus(
                        item,
                        StoreStatus.rejected,
                        'تم رفض الطلب',
                      ),
                      onSuspend: () => _setStatus(
                        item,
                        StoreStatus.suspended,
                        'تم إيقاف المحل',
                      ),
                      onReactivate: () => _setStatus(
                        item,
                        StoreStatus.active,
                        'تم إعادة تفعيل المحل',
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onChanged});

  final StoreStatus? selected;
  final ValueChanged<StoreStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('الكل'),
            selected: selected == null,
            onSelected: (_) => onChanged(null),
          ),
          for (final status in StoreStatus.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(status.label),
              selected: selected == status,
              onSelected: (_) => onChanged(status),
            ),
          ],
        ],
      ),
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({
    required this.item,
    required this.onApprove,
    required this.onReject,
    required this.onSuspend,
    required this.onReactivate,
  });

  final AdminStore item;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onSuspend;
  final VoidCallback onReactivate;

  @override
  Widget build(BuildContext context) {
    final store = item.store;
    final textTheme = Theme.of(context).textTheme;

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
                    store.name,
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                StoreStatusChip(status: store.status),
              ],
            ),
            const SizedBox(height: 8),
            Text('المدينة: ${store.city}'),
            Text('هاتف المحل: ${store.phone}'),
            Text(
              'صاحب المحل: ${item.ownerName}'
              '${item.ownerPhone == null ? '' : ' - ${item.ownerPhone}'}',
            ),
            if (store.description != null) ...[
              const SizedBox(height: 4),
              Text(store.description!, style: textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: switch (store.status) {
                StoreStatus.pending => [
                    FilledButton(onPressed: onApprove, child: const Text('قبول')),
                    OutlinedButton(onPressed: onReject, child: const Text('رفض')),
                  ],
                StoreStatus.active => [
                    OutlinedButton(
                      onPressed: onSuspend,
                      child: const Text('إيقاف'),
                    ),
                  ],
                StoreStatus.suspended => [
                    FilledButton(
                      onPressed: onReactivate,
                      child: const Text('إعادة التفعيل'),
                    ),
                  ],
                StoreStatus.rejected => [
                    FilledButton(
                      onPressed: onApprove,
                      child: const Text('قبول الآن'),
                    ),
                  ],
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanPickerDialog extends StatefulWidget {
  const _PlanPickerDialog({required this.plans});

  final List<Plan> plans;

  @override
  State<_PlanPickerDialog> createState() => _PlanPickerDialogState();
}

class _PlanPickerDialogState extends State<_PlanPickerDialog> {
  late Plan _selected = widget.plans.first;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('اختر الباقة'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final plan in widget.plans)
              ListTile(
                selected: plan == _selected,
                title: Text(plan.name),
                subtitle: Text(
                  '${formatMoney(plan.monthlyPrice)} / شهر'
                  ' + عمولة ${plan.commissionPercent}%',
                ),
                trailing: Icon(
                  plan == _selected
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                ),
                onTap: () => setState(() => _selected = plan),
              ),
            const SizedBox(height: 8),
            Text(
              'يبدأ المحل بفترة تجريبية 14 يوماً.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _selected),
          child: const Text('قبول'),
        ),
      ],
    );
  }
}
