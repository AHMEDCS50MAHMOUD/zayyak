import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/admin/domain/entities/admin_overview.dart';
import 'package:zayyak/features/admin/presentation/providers/admin_providers.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(adminOverviewProvider);
    await ref.read(adminOverviewProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    final overview = ref.watch(adminOverviewProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم'),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(adminOverviewProvider),
          ),
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: overview.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('تعذر تحميل البيانات'),
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(adminOverviewProvider),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'مرحباً ${user?.fullName ?? ''}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _StoresCard(overview: data),
              const SizedBox(height: 16),
              _StatsWrap(overview: data),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoresCard extends StatelessWidget {
  const _StoresCard({required this.overview});

  final AdminOverview overview;

  @override
  Widget build(BuildContext context) {
    final pending = overview.storesPending;
    return Card(
      child: ListTile(
        leading: Badge(
          isLabelVisible: pending > 0,
          label: Text('$pending'),
          child: const Icon(Icons.storefront_outlined),
        ),
        title: const Text('إدارة المحلات'),
        subtitle: Text(
          pending > 0
              ? 'يوجد $pending طلب بانتظار موافقتك'
              : 'لا توجد طلبات معلّقة',
        ),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => context.push(AppRoutes.adminStores),
      ),
    );
  }
}

class _StatsWrap extends StatelessWidget {
  const _StatsWrap({required this.overview});

  final AdminOverview overview;

  @override
  Widget build(BuildContext context) {
    final cards = <_StatCard>[
      _StatCard(
        title: 'المحلات النشطة',
        value: formatCount(overview.storesActive),
        icon: Icons.store_mall_directory_outlined,
      ),
      _StatCard(
        title: 'العملاء',
        value: formatCount(overview.customers),
        icon: Icons.people_outline,
      ),
      _StatCard(
        title: 'الطلبات',
        value: formatCount(overview.orders),
        icon: Icons.receipt_long_outlined,
      ),
      _StatCard(
        title: 'إجمالي المبيعات',
        value: formatMoney(overview.gmv),
        icon: Icons.payments_outlined,
      ),
      _StatCard(
        title: 'العمولات',
        value: formatMoney(overview.commission),
        icon: Icons.percent,
      ),
      _StatCard(
        title: 'الاشتراكات',
        value: formatMoney(overview.subscriptions),
        icon: Icons.card_membership_outlined,
      ),
      _StatCard(
        title: 'إيرادات المنصة',
        value: formatMoney(overview.platformRevenue),
        icon: Icons.account_balance_wallet_outlined,
        highlight: true,
      ),
    ];

    return Wrap(spacing: 12, runSpacing: 12, children: cards);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  final String title;
  final String value;
  final IconData icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 170,
      child: Card(
        color: highlight ? scheme.primaryContainer : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
