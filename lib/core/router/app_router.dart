import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
import 'package:zayyak/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:zayyak/features/addresses/presentation/screens/addresses_screen.dart';
import 'package:zayyak/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:zayyak/features/admin/presentation/screens/admin_plans_screen.dart';
import 'package:zayyak/features/admin/presentation/screens/admin_stores_screen.dart';
import 'package:zayyak/features/admin/presentation/screens/admin_subscriptions_screen.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/auth/presentation/screens/login_screen.dart';
import 'package:zayyak/features/auth/presentation/screens/register_screen.dart';
import 'package:zayyak/features/cart/presentation/screens/cart_screen.dart';
import 'package:zayyak/features/catalog/presentation/screens/explore_screen.dart';
import 'package:zayyak/features/catalog/presentation/screens/home_screen.dart';
import 'package:zayyak/features/catalog/presentation/screens/product_details_screen.dart';
import 'package:zayyak/features/catalog/presentation/screens/shops_screen.dart';
import 'package:zayyak/features/catalog/presentation/screens/store_page_screen.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon.dart';
import 'package:zayyak/features/coupons/presentation/screens/coupon_form_screen.dart';
import 'package:zayyak/features/coupons/presentation/screens/coupons_screen.dart';
import 'package:zayyak/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:zayyak/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zayyak/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:zayyak/features/orders/presentation/screens/checkout_screen.dart';
import 'package:zayyak/features/orders/presentation/screens/my_orders_screen.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/presentation/screens/product_form_screen.dart';
import 'package:zayyak/features/products/presentation/screens/store_products_screen.dart';
import 'package:zayyak/features/profile/presentation/screens/profile_screen.dart';
import 'package:zayyak/features/reports/presentation/screens/reports_screen.dart';
import 'package:zayyak/features/store_orders/presentation/screens/store_orders_screen.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';
import 'package:zayyak/features/stores/presentation/screens/register_store_screen.dart';
import 'package:zayyak/features/stores/presentation/screens/store_dashboard_screen.dart';
import 'package:zayyak/features/stores/presentation/screens/store_pending_screen.dart';
import 'package:zayyak/features/subscriptions/presentation/screens/store_subscription_screen.dart';
import 'package:zayyak/shared/widgets/app_shell.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const onboarding = '/onboarding';
  static const home = '/';
  static const explore = '/explore';
  static const profile = '/profile';
  static const admin = '/admin';
  static const adminStores = '/admin/stores';
  static const adminPlans = '/admin/plans';
  static const adminSubscriptions = '/admin/subscriptions';
  static const store = '/store';
  static const storeRegister = '/store/register';
  static const storePending = '/store/pending';
  static const storeProducts = '/store/products';
  static const storeProductForm = '/store/products/form';
  static const storeOrders = '/store/orders';
  static const storeReports = '/store/reports';
  static const storeCoupons = '/store/coupons';
  static const storeCouponForm = '/store/coupons/form';
  static const storeSubscription = '/store/subscription';
  static const product = '/product';
  static const shop = '/shop';
  static const shops = '/shops';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const orders = '/orders';
  static const addresses = '/addresses';
  static const addressForm = '/addresses/form';
  static const notifications = '/notifications';
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(authControllerProvider, (previous, next) => refresh.value++)
    ..listen(myStoreProvider, (previous, next) => refresh.value++)
    ..listen(onboardingDoneProvider, (previous, next) => refresh.value++)
    ..onDispose(refresh.dispose);

  String? redirect(BuildContext context, GoRouterState state) {
    final auth = ref.read(authControllerProvider);
    final location = state.matchedLocation;
    final onSplash = location == AppRoutes.splash;
    final onboardingDone = ref.read(onboardingDoneProvider).value ?? true;

    if (!onboardingDone) {
      return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
    }

    if (auth.isLoading) return onSplash ? null : AppRoutes.splash;

    final user = auth.value;
    final onAuthPage =
        location == AppRoutes.login || location == AppRoutes.register;

    // Signed out
    if (user == null) return onAuthPage ? null : AppRoutes.login;

    // Platform admin
    if (user.isAdmin) {
      return (onAuthPage || onSplash) ? AppRoutes.admin : null;
    }

    // Store owner: route by the state of the store application
    if (user.isStoreOwner) {
      final storeState = ref.read(myStoreProvider);
      if (storeState.isLoading) return onSplash ? null : AppRoutes.splash;

      final store = storeState.value;
      if (store == null) {
        return location == AppRoutes.storeRegister
            ? null
            : AppRoutes.storeRegister;
      }

      // Open to every store owner whatever the state of the store. A store that
      // was suspended because its subscription expired must still be able to
      // see why and how to renew, and to read its notifications.
      if (location == AppRoutes.storeSubscription ||
          location == AppRoutes.notifications) {
        return null;
      }

      if (!store.isActive) {
        return location == AppRoutes.storePending
            ? null
            : AppRoutes.storePending;
      }
      // The dashboard and every page under /store/ except the application
      // screens (register / pending) are open to an active store owner.
      final inStoreArea = location == AppRoutes.store ||
          (location.startsWith('${AppRoutes.store}/') &&
              location != AppRoutes.storeRegister &&
              location != AppRoutes.storePending);
      return inStoreArea ? null : AppRoutes.store;
    }

    // Customer (may open the store application form)
    if (location == AppRoutes.storeRegister) return null;
    if (onAuthPage ||
        onSplash ||
        location.startsWith(AppRoutes.admin) ||
        location.startsWith(AppRoutes.store)) {
      return AppRoutes.home;
    }
    return null;
  }

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: redirect,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => RegisterScreen(
          asMerchant: state.uri.queryParameters['merchant'] == 'true',
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.explore,
            builder: (context, state) => ExploreScreen(
              initialCategoryId: state.uri.queryParameters['category'],
            ),
          ),
          GoRoute(
            path: AppRoutes.cart,
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => const MyOrdersScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.product,
        redirect: (context, state) =>
        state.extra is Product ? null : AppRoutes.home,
        builder: (context, state) =>
            ProductDetailsScreen(product: state.extra! as Product),
      ),
      GoRoute(
        path: AppRoutes.shop,
        redirect: (context, state) =>
        state.extra is Store ? null : AppRoutes.home,
        builder: (context, state) =>
            StorePageScreen(store: state.extra! as Store),
      ),
      GoRoute(
        path: AppRoutes.shops,
        builder: (context, state) => const ShopsScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: AppRoutes.addresses,
        builder: (context, state) => const AddressesScreen(),
      ),
      GoRoute(
        path: AppRoutes.addressForm,
        builder: (context, state) =>
            AddressFormScreen(address: state.extra as CustomerAddress?),
      ),
      // Shared by every role (customer, store owner, admin): no bottom bar.
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminStores,
        builder: (context, state) => const AdminStoresScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminPlans,
        builder: (context, state) => const AdminPlansScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminSubscriptions,
        builder: (context, state) => const AdminSubscriptionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.store,
        builder: (context, state) => const StoreDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.storeProducts,
        builder: (context, state) => const StoreProductsScreen(),
      ),
      GoRoute(
        path: AppRoutes.storeProductForm,
        builder: (context, state) =>
            ProductFormScreen(product: state.extra as Product?),
      ),
      GoRoute(
        path: AppRoutes.storeOrders,
        builder: (context, state) => const StoreOrdersScreen(),
      ),
      GoRoute(
        path: AppRoutes.storeReports,
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: AppRoutes.storeCoupons,
        builder: (context, state) => const CouponsScreen(),
      ),
      GoRoute(
        path: AppRoutes.storeCouponForm,
        builder: (context, state) =>
            CouponFormScreen(coupon: state.extra as Coupon?),
      ),
      GoRoute(
        path: AppRoutes.storeSubscription,
        builder: (context, state) => const StoreSubscriptionScreen(),
      ),
      GoRoute(
        path: AppRoutes.storeRegister,
        builder: (context, state) => const RegisterStoreScreen(),
      ),
      GoRoute(
        path: AppRoutes.storePending,
        builder: (context, state) => const StorePendingScreen(),
      ),
    ],
  );
});