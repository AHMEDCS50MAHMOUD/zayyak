import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/reports/presentation/providers/reports_providers.dart';
import 'package:zayyak/features/store_orders/presentation/providers/store_orders_providers.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';
import 'package:zayyak/features/subscriptions/presentation/widgets/subscription_banner.dart';

class StoreDashboardScreen extends ConsumerWidget {
  const StoreDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(myStoreProvider).value;
    final orders = ref.watch(storeOrdersProvider).value ?? const [];
    final report = ref.watch(salesReportProvider(30)).value;
    final pending = orders.where((o) => o.status == OrderStatus.pending).length;
    final confirmed = orders
        .where((o) => o.status == OrderStatus.confirmed)
        .length;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                MediaQuery.of(context).padding.top + AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              decoration: const BoxDecoration(color: AppColors.darkSection),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Zayyak',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                color: AppColors.taupe,
                                fontWeight: FontWeight.w600,
                                letterSpacing: .5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              store?.name ?? 'متجرك',
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButtonTheme(
                        data: IconButtonThemeData(
                          style: IconButton.styleFrom(
                            foregroundColor: AppColors.lightText,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const NotificationBell(),
                            IconButton(
                              icon: const Icon(Icons.logout_rounded, size: 22),
                              tooltip: 'تسجيل الخروج',
                              onPressed: () => ref
                                  .read(authControllerProvider.notifier)
                                  .signOut(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // KPI row
                  if (report != null)
                    Row(
                      children: [
                        _KpiMini(
                          label: 'مبيعات الشهر',
                          value: formatMoney(report.netRevenue),
                        ),
                        const _KpiDivider(),
                        _KpiMini(
                          label: 'الطلبات',
                          value: '${report.totalOrders}',
                        ),
                        const _KpiDivider(),
                        _KpiMini(
                          label: 'جديدة',
                          value: '$pending',
                          highlight: pending > 0,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),

          // ── Menu tiles ──────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SubscriptionBanner(),
                const SizedBox(height: AppSpacing.sm),
                _DashTile(
                  icon: Icons.subscriptions_outlined,
                  color: const Color(0xFF4A6C8C),
                  title: 'الاشتراك',
                  subtitle: 'الباقة وتاريخ الانتهاء وسجل المدفوعات',
                  onTap: () => context.push(AppRoutes.storeSubscription),
                ),
                const SizedBox(height: AppSpacing.sm),
                _DashTile(
                  icon: Icons.receipt_long_rounded,
                  color: const Color(0xFF4A6C8C),
                  title: 'الطلبات',
                  subtitle: pending > 0
                      ? '$pending طلب جديد بانتظار التأكيد'
                      : confirmed > 0
                      ? '$confirmed طلب تم تأكيده'
                      : 'لا توجد طلبات جديدة',
                  badge: pending,
                  onTap: () => context.push(AppRoutes.storeOrders),
                ),
                const SizedBox(height: AppSpacing.sm),
                _DashTile(
                  icon: Icons.checkroom_rounded,
                  color: AppColors.taupe,
                  title: 'المنتجات والمخزون',
                  subtitle: 'أضف وعدّل منتجاتك بمقاساتها وألوانها',
                  onTap: () => context.push(AppRoutes.storeProducts),
                ),
                const SizedBox(height: AppSpacing.sm),
                _DashTile(
                  icon: Icons.bar_chart_rounded,
                  color: const Color(0xFF4A7C59),
                  title: 'التقارير',
                  subtitle: report == null
                      ? 'المبيعات والأكثر مبيعاً'
                      : 'صافي ${formatMoney(report.netRevenue)} هذا الشهر',
                  onTap: () => context.push(AppRoutes.storeReports),
                ),
                const SizedBox(height: AppSpacing.sm),
                _DashTile(
                  icon: Icons.local_offer_rounded,
                  color: const Color(0xFF7A5C8C),
                  title: 'الكوبونات',
                  subtitle: 'أكواد خصم لعملائك',
                  onTap: () => context.push(AppRoutes.storeCoupons),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiMini extends StatelessWidget {
  const _KpiMini({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.warning : AppColors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              color: AppColors.lightText,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiDivider extends StatelessWidget {
  const _KpiDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: AppColors.white.withValues(alpha: 0.1),
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    );
  }
}

class _DashTile extends StatelessWidget {
  const _DashTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.badge = 0,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final int badge;
  final VoidCallback? onTap;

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
              child: Stack(
                children: [
                  Center(child: Icon(icon, color: color, size: 24)),
                  if (badge > 0)
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$badge',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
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
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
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
