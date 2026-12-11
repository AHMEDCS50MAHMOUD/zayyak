import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
import 'package:zayyak/features/addresses/presentation/providers/addresses_providers.dart';
import 'package:zayyak/features/addresses/presentation/widgets/address_tile.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(myAddressesProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('عناويني'),
        backgroundColor: AppColors.cream,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.white,
        onPressed: () => context.push(AppRoutes.addressForm),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'عنوان جديد',
          style: TextStyle(fontFamily: AppFonts.family, fontWeight: FontWeight.w600),
        ),
      ),
      body: addresses.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.taupe),
        ),
        error: (e, _) => EmptyState(
          icon: Icons.wifi_off_outlined,
          title: 'تعذر التحميل',
          actionLabel: 'إعادة المحاولة',
          onAction: () => ref.invalidate(myAddressesProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.location_on_outlined,
              title: 'لا توجد عناوين بعد',
              subtitle: 'أضف عنوانك لتسريع الطلب في المرة القادمة',
              actionLabel: 'إضافة عنوان',
              onAction: () => context.push(AppRoutes.addressForm),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              100,
            ),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final addr = items[index];
              return AddressTile(
                address: addr,
                onTap: () {},
                onEdit: () => context.push(AppRoutes.addressForm, extra: addr),
                onDelete: () => _delete(context, ref, addr),
                onSetDefault: () => _setDefault(ref, addr.id),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    CustomerAddress addr,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف العنوان'),
        content: Text('هل تريد حذف "${addr.label}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final result = await ref
        .read(addressesRepositoryProvider)
        .deleteAddress(addr.id);
    if (!context.mounted) return;
    result.match(
      (f) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        ref.invalidate(myAddressesProvider);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم حذف العنوان')));
      },
    );
  }

  Future<void> _setDefault(WidgetRef ref, String addressId) async {
    await ref.read(addressesRepositoryProvider).setDefault(addressId);
    ref.invalidate(myAddressesProvider);
  }
}
