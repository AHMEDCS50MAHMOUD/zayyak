// ─────────────────────────────────────────────────────────────────────────────
// PATCH — add to app_router.dart
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. New imports:
//    import 'package:zayyak/features/admin/presentation/screens/admin_subscriptions_screen.dart';
//    import 'package:zayyak/features/subscriptions/presentation/screens/store_subscription_screen.dart';
//
// 2. New constants in AppRoutes:
//    static const storeSubscription  = '/store/subscription';
//    static const adminSubscriptions = '/admin/subscriptions';
//
// 3. New routes (inside the routes list):
//    GoRoute(
//      path: AppRoutes.storeSubscription,
//      builder: (context, state) => const StoreSubscriptionScreen(),
//    ),
//    GoRoute(
//      path: AppRoutes.adminSubscriptions,
//      builder: (context, state) => const AdminSubscriptionsScreen(),
//    ),
//
// ─────────────────────────────────────────────────────────────────────────────
