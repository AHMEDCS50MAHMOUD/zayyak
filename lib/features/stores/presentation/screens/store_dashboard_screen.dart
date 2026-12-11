import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:zayyak/features/reports/domain/entities/daily_sales.dart';
import 'package:zayyak/features/reports/presentation/widgets/sales_bar_chart.dart';
import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';
import 'package:zayyak/features/store_dashboard/presentation/providers/store_dashboard_providers.dart';
import 'package:zayyak/features/store_dashboard/presentation/widgets/open_orders_card.dart';
import 'package:zayyak/features/store_dashboard/presentation/widgets/stock_alerts_card.dart';
import 'package:zayyak/features/store_dashboard/presentation/widgets/store_reviews_card.dart';
import 'package:zayyak/features/store_dashboard/presentation/widgets/store_subscription_card.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';
import 'package:zayyak/shared/dashboard/dashboard_kpi_card.dart';
import 'package:zayyak/shared/dashboard/payment_stats_card.dart';
import 'package:zayyak/shared/dashboard/range_selector_bar.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';

class StoreDashboardScreen extends ConsumerWidget {
  const StoreDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(storeDashboardProvider);
    final range = ref.watch(storeDashboardRangeProvider);
    final storeName = dashboard.value?.storeName ??
        ref.watch(myStoreProvider).value?.name ??
        'متجرك';

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: RefreshIndicator(
        color: AppColors.taupe,
        onRefresh: () async {
          ref.invalidate(storeDashboardProvider);
          await ref.read(storeDashboardProvider.future);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _Header(storeName: storeName)),
            SliverToBoxAdapter(
              child: RangeSelectorBar(
                range: range,
                onChanged:
                    ref.read(storeDashboardRangeProvider.notifier).select,
              ),
            ),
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
                    onAction: () => ref.invalidate(storeDashboardProvider),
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
  const _Header({required this.storeName});

  final String storeName;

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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Zayyak',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 13,
                    color: AppColors.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  storeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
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

  final StoreDashboard data;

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
    final sub = data.subscription;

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
          if (sub != null) ...[
            StoreSubscriptionCard(subscription: sub),
            const SizedBox(height: AppSpacing.lg),
          ],

          const _SectionTitle('تحتاج إجراء'),
          OpenOrdersCard(open: data.openOrders),
          const SizedBox(height: AppSpacing.lg),

          _KpiGrid(data: data),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('الطلبات حسب الحالة'),
          _OrdersByStatus(orders: data.orders),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('المدفوعات'),
          PaymentStatsCard(stats: data.payments),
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

          const _SectionTitle('المخزون'),
          StockAlertsCard(stock: data.stock),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('تقييمات العملاء'),
          StoreReviewsCard(reviews: data.reviews),
          const SizedBox(height: AppSpacing.lg),

          const _SectionTitle('أدوات المتجر'),
          _ToolTile(
            icon: Icons.receipt_long_rounded,
            color: AppColors.info,
            title: 'الطلبات',
            subtitle: data.openOrders.pending > 0
                ? '${data.openOrders.pending} طلب جديد بانتظار التأكيد'
                : 'تأكيد الطلبات وشحنها وتسليمها',
            badge: data.openOrders.pending,
            onTap: () => context.push(AppRoutes.storeOrders),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ToolTile(
            icon: Icons.checkroom_rounded,
            color: AppColors.taupe,
            title: 'المنتجات والمخزون',
            subtitle: data.stock.hasAlerts
                ? '${data.stock.outOfStock + data.stock.lowStock} خيار يحتاج تجديد مخزون'
                : 'أضف وعدّل منتجاتك بمقاساتها وألوانها',
            badge: data.stock.outOfStock,
            onTap: () => context.push(AppRoutes.storeProducts),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ToolTile(
            icon: Icons.bar_chart_rounded,
            color: AppColors.success,
            title: 'التقارير',
            subtitle: 'المبيعات والأكثر مبيعاً',
            onTap: () => context.push(AppRoutes.storeReports),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ToolTile(
            icon: Icons.local_offer_rounded,
            color: const Color(0xFF7A5C8C),
            title: 'الكوبونات',
            subtitle: 'أكواد خصم لعملائك',
            onTap: () => context.push(AppRoutes.storeCoupons),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ToolTile(
            icon: Icons.subscriptions_rounded,
            color: AppColors.mutedText,
            title: 'الاشتراك',
            subtitle: sub == null
                ? 'الباقة وسجل المدفوعات'
                : 'باقة ${sub.planName} · ${sub.isExpired ? 'منتهي' : 'متبقي ${sub.daysLeft} يوم'}',
            onTap: () => context.push(AppRoutes.storeSubscription),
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

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.data});

  final StoreDashboard data;

  @override
  Widget build(BuildContext context) {
    final orders = data.orders;
    final reviews = data.reviews;

    final cards = [
      DashboardKpiCard(
        title: 'المبيعات',
        value: formatMoney(orders.sales),
        caption: 'شاملة الشحن، بدون الملغي',
        icon: Icons.trending_up_rounded,
        color: AppColors.success,
      ),
      // Only meaningful when the platform actually takes a commission.
      if (orders.commission > 0)
        DashboardKpiCard(
          title: 'صافي ما يبقى لك',
          value: formatMoney(orders.net),
          caption: 'بعد عمولة ${formatMoney(orders.commission)}',
          icon: Icons.account_balance_wallet_rounded,
          color: const Color(0xFF4A7C59),
        ),
      DashboardKpiCard(
        title: 'الطلبات',
        value: formatCount(orders.count),
        caption: '${formatCount(orders.cancelled)} ملغي',
        icon: Icons.receipt_long_rounded,
        color: AppColors.info,
      ),
      DashboardKpiCard(
        title: 'متوسط قيمة الطلب',
        value: formatMoney(orders.average),
        icon: Icons.shopping_basket_rounded,
        color: AppColors.taupe,
      ),
      DashboardKpiCard(
        title: 'تقييم المنتجات',
        value: reviews.count == 0 ? '-' : reviews.average.toStringAsFixed(1),
        caption: reviews.count == 0
            ? 'لا توجد تقييمات'
            : '${formatCount(reviews.count)} تقييم',
        icon: Icons.star_rounded,
        color: const Color(0xFFF5A623),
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

class _OrdersByStatus extends StatelessWidget {
  const _OrdersByStatus({required this.orders});

  final OrdersSummary orders;

  @override
  Widget build(BuildContext context) {
    final rows = <(OrderStatus, int)>[
      (OrderStatus.pending, orders.pending),
      (OrderStatus.confirmed, orders.confirmed),
      (OrderStatus.shipped, orders.shipped),
      (OrderStatus.delivered, orders.delivered),
      (OrderStatus.cancelled, orders.cancelled),
    ];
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
      child: Row(
        children: [
          for (final (status, count) in rows)
            Expanded(
              child: Column(
                children: [
                  Text(
                    formatCount(count),
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: status.statusColor,
                    ),
                  ),
                  Text(
                    status.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 11,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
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
