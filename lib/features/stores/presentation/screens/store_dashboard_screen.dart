import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/store_orders/presentation/providers/store_orders_providers.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

class StoreDashboardScreen extends ConsumerWidget {
  const StoreDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(myStoreProvider).value;
    final orders = ref.watch(storeOrdersProvider).value ?? const [];
    final pending = orders.where((o) => o.status == OrderStatus.pending).length;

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
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SectionTile(
                icon: Icons.receipt_long_outlined,
                title: 'الطلبات',
                subtitle: pending > 0
                    ? 'لديك $pending طلب جديد بانتظار التأكيد'
                    : 'لا توجد طلبات جديدة',
                badge: pending,
                onTap: () => context.push(AppRoutes.storeOrders),
              ),
              _SectionTile(
                icon: Icons.checkroom_outlined,
                title: 'المنتجات والمخزون',
                subtitle: 'أضف منتجاتك بمقاساتها وألوانها',
                onTap: () => context.push(AppRoutes.storeProducts),
              ),
              _SectionTile(
                icon: Icons.bar_chart_outlined,
                title: 'التقارير',
                subtitle: 'المبيعات والأكثر مبيعاً',
                onTap: () => context.push(AppRoutes.storeReports),
              ),
              _SectionTile(
                icon: Icons.local_offer_outlined,
                title: 'الكوبونات',
                subtitle: 'أكواد خصم لعملائك',
                onTap: () => context.push(AppRoutes.storeCoupons),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        enabled: onTap != null,
        leading: Badge(
          isLabelVisible: badge > 0,
          label: Text('$badge'),
          child: Icon(icon),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: onTap == null ? null : const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }
}
