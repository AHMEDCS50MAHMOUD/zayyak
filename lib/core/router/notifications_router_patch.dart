// ─────────────────────────────────────────────────────────────────────────────
// PATCH — add to app_router.dart
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. New import:
//    import 'package:zayyak/features/notifications/presentation/screens/notifications_screen.dart';
//
// 2. New constant in AppRoutes:
//    static const notifications = '/notifications';
//
// 3. New route (add inside the ShellRoute's routes list so bottom nav stays):
//    GoRoute(
//      path: AppRoutes.notifications,
//      builder: (context, state) => const NotificationsScreen(),
//    ),
//
// ─────────────────────────────────────────────────────────────────────────────
