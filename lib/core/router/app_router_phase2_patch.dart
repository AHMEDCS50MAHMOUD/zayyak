// ─────────────────────────────────────────────────────────────────────────────
// PHASE 2 PATCH — add to your existing app_router.dart
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. New imports:
//    import 'package:zayyak/features/catalog/presentation/screens/explore_screen.dart';
//    import 'package:zayyak/features/catalog/presentation/screens/product_details_screen.dart';
//    import 'package:zayyak/features/profile/presentation/screens/profile_screen.dart';
//    import 'package:zayyak/shared/widgets/app_shell.dart';
//
// 2. Add these constants in AppRoutes:
//    static const explore  = '/explore';
//    static const profile  = '/profile';
//
// 3. Replace the current customer routes (home / product / shop / cart /
//    checkout / orders) with ShellRoute so the bottom nav persists:
//
//    ShellRoute(
//      builder: (context, state, child) => AppShell(child: child),
//      routes: [
//        GoRoute(path: AppRoutes.home,
//            builder: (c, s) => const HomeScreen()),
//        GoRoute(path: AppRoutes.explore,
//            builder: (c, s) => ExploreScreen(
//              initialCategoryId: s.uri.queryParameters['category'])),
//        GoRoute(path: AppRoutes.cart,
//            builder: (c, s) => const CartScreen()),
//        GoRoute(path: AppRoutes.orders,
//            builder: (c, s) => const MyOrdersScreen()),
//        GoRoute(path: AppRoutes.profile,
//            builder: (c, s) => const ProfileScreen()),
//      ],
//    ),
//    // These are full-screen (no bottom nav):
//    GoRoute(path: AppRoutes.product,
//        builder: (c, s) => ProductDetailsScreen(
//          product: s.extra! as Product)),
//    GoRoute(path: AppRoutes.shop,
//        builder: (c, s) => StorePageScreen(
//          store: s.extra! as Store)),
//    GoRoute(path: AppRoutes.checkout,
//        builder: (c, s) => const CheckoutScreen()),
//
// 4. In redirect(), update the customer section:
//    if (onAuthPage || onSplash || location.startsWith('/store') ||
//        location.startsWith('/admin')) {
//      return AppRoutes.home;
//    }
//    return null;
//
// ─────────────────────────────────────────────────────────────────────────────
