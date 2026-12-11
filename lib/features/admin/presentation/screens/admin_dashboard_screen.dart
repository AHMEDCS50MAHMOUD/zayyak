import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/admin/domain/entities/admin_dashboard.dart';
import 'package:zayyak/features/admin/presentation/providers/admin_dashboard_providers.dart';
import 'package:zayyak/features/admin/presentation/widgets/activity_feed.dart';
import 'package:zayyak/features/admin/presentation/widgets/dashboard_kpi_card.dart';
import 'package:zayyak/features/admin/presentation/widgets/dashboard_range_selector.dart';
import 'package:zayyak/features/admin/presentation/widgets/payment_stats_card.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:zayyak/features/reports/domain/entities/daily_sales.dart';
import 'package:zayyak/features/reports/presentation/widgets/sales_bar_chart.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(adminDashboardProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: RefreshIndicator(
        color: AppColors.taupe,
        onRefresh: () async {
          ref.invalidate(adminDashboardProvider);
          await ref.read(adminDashboardProvider.future);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: _Header()),
            const SliverToBoxAdapter(child: DashboardRangeSelector()),
            SliverToBoxAdapter(
              child: dashboard.when(
                loading: () => const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.taupe),
                  ),
                ),
                error: (error, _) => Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: EmptyState(
                    icon: Icons.wifi_off_outlined,
                    title: 'تعذر تحميل البيانات',
                    subtitle: error.toString(),
                    actionLabel: 'إعادة المحاولة',
                    onAction: () => ref.invalidate(adminDashboardProvider),
                  ),
                ),
                data: (data) => _Body(data: data),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── header ────────────────────────────────────────────────────────────────

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        MediaQuery.of(context).padding.top + AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      color: AppColors.darkSection,
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zayyak',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 13,
                    color: AppColors.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'لوحة الإدارة',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
          // The bell and the logout button sit on a dark background.
          IconButtonTheme(
            data: IconButtonThemeData(
              style: IconButton.styleFrom(foregroundColor: AppColors.lightText),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const NotificationBell(),
                IconButton(
                  tooltip: 'تسجيل الخروج',
                  icon: const Icon(Icons.logout_rounded, size: 22),
                  onPressed: () =>
                      ref.read(authControllerProvider.notifier).signOut(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── body ──────────────────────────────────────────────────────────────────

class _Body extends StatelessWidget {
  const _Body({required this.data});

  final AdminDashboard data;

  @override
  Widget build(BuildContext context) {
    final salesDays = [
      for (final d in data.daily)
        DailySales(
          day: d.day,
          ordersCount: d.orders,
          revenue: d.sales,
          commission: 0,
        ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xxxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (data.stores.pending > 0) ...[
            _PendingBanner(count: data.stores.pending),
            const SizedBox(height: AppSpacing.md),
          ],
          _KpiGrid(data: data),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('الاشتراكات'),
          _SubscriptionsCard(stats: data.subscriptions),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('المحلات'),
          _StoresCard(stats: data.stores),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('المدفوعات'),
          PaymentStatsCard(stats: data.payments),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('الطلبات حسب الحالة'),
          _OrdersByStatus(stats: data.orders),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('المبيعات اليومية'),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.divider, width: .8),
            ),
            child: SalesBarChart(days: salesDays),
          ),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('آخر النشاطات'),
          ActivityFeed(items: data.recent),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('أدوات الإدارة'),
          _ToolTile(
            icon: Icons.storefront_rounded,
            color: AppColors.taupe,
            title: 'إدارة المحلات',
            subtitle: data.stores.pending > 0
                ? '${data.stores.pending} طلب بانتظار الموافقة'
                : 'قبول المحلات وإيقافها وتفعيلها',
            badge: data.stores.pending,
            onTap: () => context.push(AppRoutes.adminStores),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ToolTile(
            icon: Icons.subscriptions_rounded,
            color: const Color(0xFF4A6C8C),
            title: 'الاشتراكات',
            subtitle: 'متابعة وتجديد اشتراكات المحلات',
            badge: data.subscriptions.expiringSoon,
            onTap: () => context.push(AppRoutes.adminSubscriptions),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ToolTile(
            icon: Icons.workspace_premium_rounded,
            color: const Color(0xFF7A5C8C),
            title: 'الباقات',
            subtitle: 'إنشاء الباقات وتعديل أسعارها وتفعيلها',
            onTap: () => context.push(AppRoutes.adminPlans),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.charcoal,
        ),
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.adminStores),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.pending_actions_rounded, color: AppColors.warning),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                '$count ${count == 1 ? 'محل' : 'محلات'} بانتظار موافقتك',
                style: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: AppColors.warning),
          ],
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.data});

  final AdminDashboard data;

  @override
  Widget build(BuildContext context) {
    final cards = [
      DashboardKpiCard(
        title: 'العملاء',
        value: formatCount(data.customers.total),
        caption: '+${formatCount(data.customers.newInRange)} جديد في الفترة',
        icon: Icons.people_rounded,
        color: const Color(0xFF7A5C8C),
      ),
      DashboardKpiCard(
        title: 'المحلات',
        value: formatCount(data.stores.total),
        caption: '${formatCount(data.stores.active)} نشط',
        icon: Icons.storefront_rounded,
        color: AppColors.taupe,
      ),
      DashboardKpiCard(
        title: 'الطلبات',
        value: formatCount(data.orders.count),
        caption: '${formatCount(data.orders.cancelled)} ملغي',
        icon: Icons.receipt_long_rounded,
        color: AppColors.info,
      ),
      DashboardKpiCard(
        title: 'إجمالي المبيعات',
        value: formatMoney(data.orders.sales),
        caption: 'شاملة الشحن، بدون الملغي',
        icon: Icons.trending_up_rounded,
        color: AppColors.success,
      ),
      DashboardKpiCard(
        title: 'إيراد الاشتراكات',
        value: formatMoney(data.subscriptions.revenueInRange),
        caption: 'الإجمالي ${formatMoney(data.subscriptions.revenueTotal)}',
        icon: Icons.account_balance_wallet_rounded,
        color: const Color(0xFF4A7C59),
      ),
      DashboardKpiCard(
        title: 'عمولات الطلبات',
        value: formatMoney(data.orders.commission),
        caption: 'حسب باقة كل محل',
        icon: Icons.percent_rounded,
        color: AppColors.mutedText,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 3 : 2;
        const gap = AppSpacing.md;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          formatCount(value),
          style: TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 11,
            color: AppColors.mutedText,
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.divider, width: .8),
      ),
      child: Row(children: [for (final c in children) Expanded(child: c)]),
    );
  }
}

class _SubscriptionsCard extends StatelessWidget {
  const _SubscriptionsCard({required this.stats});

  final SubscriptionStats stats;

  @override
  Widget build(BuildContext context) {
    return _StatsRow(
      children: [
        _MiniStat(value: stats.active, label: 'نشطة', color: AppColors.success),
        _MiniStat(
          value: stats.expiringSoon,
          label: 'تنتهي خلال 7 أيام',
          color: AppColors.warning,
        ),
        _MiniStat(
          value: stats.expired,
          label: 'منتهية',
          color: AppColors.error,
        ),
      ],
    );
  }
}

class _StoresCard extends StatelessWidget {
  const _StoresCard({required this.stats});

  final StoreStats stats;

  @override
  Widget build(BuildContext context) {
    return _StatsRow(
      children: [
        _MiniStat(value: stats.active, label: 'نشطة', color: AppColors.success),
        _MiniStat(
          value: stats.pending,
          label: 'بانتظار الموافقة',
          color: AppColors.warning,
        ),
        _MiniStat(
          value: stats.suspended,
          label: 'موقوفة',
          color: AppColors.error,
        ),
        _MiniStat(
          value: stats.rejected,
          label: 'مرفوضة',
          color: AppColors.mutedText,
        ),
      ],
    );
  }
}

class _OrdersByStatus extends StatelessWidget {
  const _OrdersByStatus({required this.stats});

  final OrderStats stats;

  @override
  Widget build(BuildContext context) {
    final rows = <(OrderStatus, int)>[
      (OrderStatus.pending, stats.pending),
      (OrderStatus.confirmed, stats.confirmed),
      (OrderStatus.shipped, stats.shipped),
      (OrderStatus.delivered, stats.delivered),
      (OrderStatus.cancelled, stats.cancelled),
    ];
    return _StatsRow(
      children: [
        for (final (status, count) in rows)
          _MiniStat(
            value: count,
            label: status.label,
            color: status.statusColor,
          ),
      ],
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.divider, width: .8),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Badge(
                isLabelVisible: badge > 0,
                label: Text('$badge'),
                child: Icon(icon, color: color, size: 24),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 12,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.mutedText,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
