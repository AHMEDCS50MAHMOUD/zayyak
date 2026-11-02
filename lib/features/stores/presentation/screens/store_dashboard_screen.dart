import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

/// Placeholder - replaced by products / orders / reports of the store owner.
class StoreDashboardScreen extends ConsumerWidget {
  const StoreDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(myStoreProvider).value;
    return Scaffold(
      appBar: AppBar(
        title: Text(store?.name ?? 'لوحة المتجر'),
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
        child: Text(
          'متجرك نشط ✅\nهنا ستجد المنتجات والطلبات والتقارير.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
