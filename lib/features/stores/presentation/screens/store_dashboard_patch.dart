// ─────────────────────────────────────────────────────────────────────────────
// PATCH — add to StoreDashboardScreen in store_dashboard_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. New imports:
//    import 'package:zayyak/features/subscriptions/presentation/providers/subscriptions_providers.dart';
//    import 'package:zayyak/features/subscriptions/presentation/widgets/subscription_banner.dart';
//
// 2. In build(), watch the subscription:
//    final sub = ref.watch(mySubscriptionProvider).value;
//
// 3. At the TOP of your ListView children (before the orders tile):
//    const SubscriptionBanner(),
//    const SizedBox(height: AppSpacing.sm),
//
// 4. Add a new tile after the reports tile:
//    _DashTile(
//      icon: Icons.subscriptions_outlined,
//      color: const Color(0xFF4A6C8C),
//      title: 'الاشتراك',
//      subtitle: sub == null
//          ? 'لا يوجد اشتراك نشط'
//          : '${sub.planName} · ${sub.daysRemaining.toInt()} يوم متبقي',
//      onTap: () => context.push(AppRoutes.storeSubscription),
//    ),
//
// ─────────────────────────────────────────────────────────────────────────────
