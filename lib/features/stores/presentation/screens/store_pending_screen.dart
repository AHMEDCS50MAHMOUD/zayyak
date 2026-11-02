import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';
import 'package:zayyak/features/stores/presentation/widgets/store_status_chip.dart';

/// Shown to store owners whose store is not active yet.
class StorePendingScreen extends ConsumerWidget {
  const StorePendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(myStoreProvider).value;
    final status = store?.status ?? StoreStatus.pending;

    final (icon, title, message) = switch (status) {
      StoreStatus.pending => (
          Icons.hourglass_top,
          'طلبك قيد المراجعة',
          'استلمنا طلب متجرك وسنراجعه قريباً. '
              'اضغط تحديث الحالة للتحقق من القرار.',
        ),
      StoreStatus.rejected => (
          Icons.cancel_outlined,
          'تم رفض الطلب',
          'للأسف لم نتمكن من قبول طلب متجرك. تواصل معنا لمعرفة التفاصيل.',
        ),
      StoreStatus.suspended => (
          Icons.pause_circle_outline,
          'المتجر موقوف مؤقتاً',
          'تم إيقاف متجرك مؤقتاً. تواصل معنا لإعادة التفعيل.',
        ),
      StoreStatus.active => (
          Icons.check_circle_outline,
          'متجرك نشط',
          'جاري تحويلك للوحة التحكم...',
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(store?.name ?? 'متجري'),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 72, color: status.color),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(myStoreProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('تحديث الحالة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
